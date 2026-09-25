import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

function generateCertId(category: string): string {
	const prefix = (category || 'spec').toUpperCase().slice(0, 5);
	const rand = Math.random().toString(36).substring(2, 8).toUpperCase();
	const time = Date.now().toString(36).slice(-4).toUpperCase();
	return `NW-${prefix}-${rand}-${time}`;
}

export async function GET({
	params,
	request,
	platform,
	url,
}: {
	params: { slug: string };
	request: Request;
	platform: App.Platform;
	url: URL;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);
		const trackSlug = params.slug;

		// 1. Fetch learnlist
		const track = await db
			.prepare('SELECT * FROM learnlists WHERE slug = ? OR id = ?')
			.bind(trackSlug, trackSlug)
			.first<any>();

		if (!track) {
			return jsonResponse({ success: false, error: 'LearnList not found.' }, 404);
		}

		const projectSlugs: string[] = JSON.parse(track.project_slugs || '[]');

		// 2. Fetch completed projects by user
		const { results: completions } = await db
			.prepare('SELECT project_slug, completed_at FROM project_completions WHERE user_id = ?')
			.bind(user.userId)
			.all<any>();

		const completedMap = new Map<string, string>();
		for (const c of completions || []) {
			completedMap.set(c.project_slug, c.completed_at || '');
		}

		// 3. Fetch enrollment
		const enrollment = await db
			.prepare('SELECT * FROM learnlist_enrollments WHERE user_id = ? AND (learnlist_id = ? OR learnlist_id = ?)')
			.bind(user.userId, track.id, track.slug)
			.first<any>();

		// 4. Fetch bookmark status
		const bookmark = await db
			.prepare('SELECT 1 FROM learnlist_bookmarks WHERE user_id = ? AND (learnlist_id = ? OR learnlist_id = ?)')
			.bind(user.userId, track.id, track.slug)
			.first<any>();

		// 5. Fetch project details from content/projects.json
		let allProjects: any[] = [];
		try {
			const baseUrl = url.origin;
			let pRes: Response;
			if ((platform as any)?.env?.ASSETS) {
				pRes = await (platform as any).env.ASSETS.fetch(new Request(`${baseUrl}/content/projects.json`));
			} else {
				pRes = await fetch(`${baseUrl}/content/projects.json`);
			}
			if (pRes && pRes.ok) {
				allProjects = await pRes.json();
			}
		} catch (e) {
			console.warn('Could not fetch projects.json directly:', e);
		}

		const projectMap = new Map<string, any>();
		for (const p of allProjects) {
			if (p && p.slug) {
				projectMap.set(p.slug, p);
			}
		}

		// Enrich each project in this learnlist
		const enrichedProjects = projectSlugs.map((slug, idx) => {
			const p = projectMap.get(slug);
			const isDone = completedMap.has(slug);
			return {
				order: idx + 1,
				slug,
				title: p?.title || formatTitleFromSlug(slug),
				description: p?.description || 'Hands-on architectural milestone project.',
				category: p?.category || track.category,
				difficulty: p?.difficulty || track.level.toLowerCase(),
				timeEstimate: p?.timeEstimate || '2 jam',
				techs: p?.techs || [],
				scenario: p?.scenario || '',
				architectureDiag: p?.architectureDiag || '',
				stepsCount: Array.isArray(p?.steps) ? p.steps.length : 3,
				isCompleted: isDone,
				completedAt: completedMap.get(slug) || null,
			};
		});

		// 6. Structure projects into Parts
		const parts = buildLearnlistParts(track.slug, enrichedProjects);

		// 7. Fetch community proof of work submissions for projects in this track
		let submissions: any[] = [];
		if (projectSlugs.length > 0) {
			const placeholders = projectSlugs.map(() => '?').join(',');
			const { results: rawDocs } = await db
				.prepare(`
					SELECT 
						pd.id, pd.project_slug, pd.title, pd.category, pd.evidence_urls, 
						pd.architecture_summary, pd.skills_gained, pd.reflection, pd.views_count,
						COALESCE(pd.endorsements_count, 0) as endorsements_count, pd.created_at,
						u.id as user_id, u.display_name as user_name, u.username as user_username, u.avatar_url as user_avatar, u.role as user_role
					FROM portfolio_documents pd
					LEFT JOIN users u ON u.id = pd.user_id
					WHERE pd.is_public = 1 AND pd.project_slug IN (${placeholders})
					ORDER BY endorsements_count DESC, pd.created_at DESC
					LIMIT 30
				`)
				.bind(...projectSlugs)
				.all<any>();

			submissions = (rawDocs || []).map((d: any) => {
				let evidence: any[] = [];
				let skills: string[] = [];
				try { evidence = JSON.parse(d.evidence_urls || '[]'); } catch {}
				try { skills = JSON.parse(d.skills_gained || '[]'); } catch {}
				return {
					id: d.id,
					projectSlug: d.project_slug,
					title: d.title,
					category: d.category,
					author: {
						id: d.user_id,
						name: d.user_name || d.user_username || 'Anonymous Builder',
						username: d.user_username || 'builder',
						avatar: d.user_avatar || null,
						role: d.user_role || 'student',
					},
					evidence,
					architectureSummary: d.architecture_summary || '',
					skillsGained: skills,
					reflection: d.reflection || '',
					viewsCount: d.views_count || 0,
					endorsementsCount: d.endorsements_count || 0,
					createdAt: d.created_at,
				};
			});
		}

		const completedCount = projectSlugs.filter((s) => completedMap.has(s)).length;
		const progressPercent = projectSlugs.length > 0 ? Math.round((completedCount / projectSlugs.length) * 100) : 0;
		const isFullyCompleted = projectSlugs.length > 0 && completedCount === projectSlugs.length;

		// Fetch top defenders for this track
		let topDefenders: any[] = [];
		try {
			const { results } = await db
				.prepare(
					`SELECT d.score, d.created_at, u.id as user_id, u.display_name, u.username, u.avatar_url
					 FROM project_architecture_defenses d
					 JOIN users u ON u.id = d.user_id
					 WHERE (d.project_slug = ? OR d.project_slug = ? OR d.project_slug = ?) AND d.passed = 1
					 ORDER BY d.score DESC, d.created_at ASC
					 LIMIT 5`
				)
				.bind(trackSlug, track.slug, `track:${track.slug}`)
				.all();
			topDefenders = results || [];
		} catch (err) {
			console.error('Failed to load top defenders:', err);
			topDefenders = [];
		}

		return jsonResponse({
			success: true,
			data: {
				id: track.id,
				slug: track.slug,
				title: track.title,
				description: track.description,
				category: track.category,
				icon: track.icon,
				level: track.level,
				estimatedHours: track.estimated_hours || 10,
				isFeatured: Boolean(track.is_featured),
				userId: track.user_id || null,
				forkedFrom: track.forked_from || null,
				totalProjects: projectSlugs.length,
				completedProjects: completedCount,
				progressPercent,
				isFullyCompleted,
				topDefenders,
				isBookmarked: Boolean(bookmark),
				submissions,
				enrollment: enrollment
					? {
							id: enrollment.id,
							status: enrollment.status,
							progressPercent: enrollment.progress_percent,
							certificateId: enrollment.certificate_id,
							completedAt: enrollment.completed_at,
							isEnrolled: true,
					  }
					: {
							isEnrolled: false,
							certificateId: null,
					  },
				parts,
				projects: enrichedProjects,
				user: {
					userId: user.userId,
					userName: user.userName,
					username: user.username,
				},
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}

export async function POST({
	params,
	request,
	platform,
}: {
	params: { slug: string };
	request: Request;
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);
		const trackSlug = params.slug;
		const body = await request.json().catch(() => ({}));
		const action = body.action || 'enroll';

		const track = await db
			.prepare('SELECT * FROM learnlists WHERE slug = ? OR id = ?')
			.bind(trackSlug, trackSlug)
			.first<any>();

		if (!track) {
			return jsonResponse({ success: false, error: 'LearnList not found.' }, 404);
		}

		if (action === 'bookmark') {
			// Toggle bookmark
			const existing = await db
				.prepare('SELECT 1 FROM learnlist_bookmarks WHERE user_id = ? AND learnlist_id = ?')
				.bind(user.userId, track.id)
				.first<any>();

			if (existing) {
				await db
					.prepare('DELETE FROM learnlist_bookmarks WHERE user_id = ? AND learnlist_id = ?')
					.bind(user.userId, track.id)
					.run();
				return jsonResponse({ success: true, isBookmarked: false, message: 'Removed from bookmarks.' });
			} else {
				await db
					.prepare('INSERT OR REPLACE INTO learnlist_bookmarks (user_id, learnlist_id) VALUES (?, ?)')
					.bind(user.userId, track.id)
					.run();
				return jsonResponse({ success: true, isBookmarked: true, message: 'Saved to bookmarks!' });
			}
		}

		if (action === 'enroll') {
			const existing = await db
				.prepare('SELECT * FROM learnlist_enrollments WHERE user_id = ? AND learnlist_id = ?')
				.bind(user.userId, track.id)
				.first<any>();

			if (!existing) {
				const enrollId = `enr-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 6)}`;
				await db
					.prepare(
						'INSERT INTO learnlist_enrollments (id, user_id, learnlist_id, status, progress_percent) VALUES (?, ?, ?, ?, 0)'
					)
					.bind(enrollId, user.userId, track.id, 'in_progress')
					.run();
			}
			return jsonResponse({ success: true, message: `Berhasil enroll ke track: ${track.title}` });
		}

		if (action === 'claim_certificate') {
			const projectSlugs: string[] = JSON.parse(track.project_slugs || '[]');
			const { results: completions } = await db
				.prepare('SELECT project_slug FROM project_completions WHERE user_id = ?')
				.bind(user.userId)
				.all<any>();

			const completedSlugs = new Set((completions || []).map((c: any) => c.project_slug));
			const missingSlugs = projectSlugs.filter((s) => !completedSlugs.has(s));

			if (missingSlugs.length > 0) {
				return jsonResponse(
					{
						success: false,
						error: `Selesaikan semua proyek terlebih dahulu (${missingSlugs.length} tersisa).`,
						missingProjects: missingSlugs,
					},
					400
				);
			}

			// Architecture Defense Gatekeeper Check:
			const defenseRow = await db
				.prepare(
					`SELECT passed, score FROM project_architecture_defenses 
					 WHERE user_id = ? AND (project_slug = ? OR project_slug = ?) AND passed = 1
					 LIMIT 1`
				)
				.bind(user.userId, track.slug, `track:${track.slug}`)
				.first<any>();

			if (!defenseRow) {
				return jsonResponse(
					{
						success: false,
						error: 'Luluskan Oral Architecture Defense terlebih dahulu (skor >= 75) sebelum sertifikat dapat diterbitkan.'
					},
					400
				);
			}

			// Existing cert?
			const existing = await db
				.prepare('SELECT * FROM learnlist_enrollments WHERE user_id = ? AND learnlist_id = ?')
				.bind(user.userId, track.id)
				.first<any>();

			if (existing?.certificate_id) {
				return jsonResponse({
					success: true,
					data: { certificateId: existing.certificate_id, trackTitle: track.title },
				});
			}

			const certId = generateCertId(track.category);
			const now = new Date().toISOString();

			if (existing) {
				await db
					.prepare(
						`UPDATE learnlist_enrollments 
						 SET status = 'completed', progress_percent = 100, certificate_id = ?, completed_at = ?, updated_at = ?
						 WHERE id = ?`
					)
					.bind(certId, now, now, existing.id)
					.run();
			} else {
				const enrollId = `enr-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 6)}`;
				await db
					.prepare(
						`INSERT INTO learnlist_enrollments 
						 (id, user_id, learnlist_id, status, progress_percent, certificate_id, completed_at, updated_at) 
						 VALUES (?, ?, ?, 'completed', 100, ?, ?, ?)`
					)
					.bind(enrollId, user.userId, track.id, certId, now, now)
					.run();
			}

			// Award 250 XP
			try {
				await db
					.prepare('UPDATE user_gamification SET total_xp = total_xp + 250 WHERE user_id = ?')
					.bind(user.userId)
					.run();
			} catch (_) {}

			return jsonResponse({
				success: true,
				data: { certificateId: certId, trackTitle: track.title, awardedXp: 250 },
			});
		}

		if (action === 'fork') {
			const forkedSlug = `${track.slug}-fork-${Math.random().toString(36).substring(2, 7)}`;
			const forkedId = `ll-custom-${Date.now().toString(36)}`;
			const customTitle = body.title || `${track.title} (Fork)`;
			const customDesc = body.description || track.description;

			await db
				.prepare(`
					INSERT INTO learnlists (id, slug, title, description, category, icon, level, project_slugs, estimated_hours, is_featured, user_id, forked_from, parts_json)
					VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?)
				`)
				.bind(
					forkedId,
					forkedSlug,
					customTitle,
					customDesc,
					track.category,
					track.icon,
					track.level,
					track.project_slugs,
					track.estimated_hours,
					user.userId,
					track.slug,
					track.parts_json || '[]'
				)
				.run();

			// Auto enroll user in the new forked roadmap
			await db
				.prepare(`
					INSERT OR IGNORE INTO learnlist_enrollments (id, user_id, learnlist_id, status, completed_projects, progress_percent)
					VALUES (?, ?, ?, 'in_progress', '[]', 0)
				`)
				.bind(`enr-fork-${Date.now().toString(36)}`, user.userId, forkedId)
				.run();

			return jsonResponse({
				success: true,
				forkedSlug,
				message: `Track berhasil di-fork! Mengalihkan ke roadmap kustom...`,
			});
		}

		return jsonResponse({ success: false, error: 'Unknown action.' }, 400);
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}

function formatTitleFromSlug(slug: string): string {
	return slug
		.split('-')
		.map((w) => w.charAt(0).toUpperCase() + w.slice(1))
		.join(' ');
}

function buildLearnlistParts(slug: string, projects: any[]): any[] {
	if (slug === 'claude-ai-second-brain') {
		const partMeta = [
			{
				partNumber: 1,
				title: 'Part 1: Model Context Protocol (MCP) Foundation',
				description: 'Bangun server MCP lokal untuk menghubungkan Claude ke catatan personal.',
				durationHrs: 2,
				slugs: ['claude-mcp-knowledge-vault'],
			},
			{
				partNumber: 2,
				title: 'Part 2: Vector Search & Obsidian Indexing',
				description: 'Implementasikan semantic search dan embedding clustering di atas catatan markdown.',
				durationHrs: 3,
				slugs: ['obsidian-semantic-search'],
			},
			{
				partNumber: 3,
				title: 'Part 3: Enterprise RAG Architecture',
				description: 'Kembangkan knowledge retrieval multi-dokumen dengan semantic chunking & reranking.',
				durationHrs: 3,
				slugs: ['rag-vector-knowledge-base'],
			},
			{
				partNumber: 4,
				title: 'Part 4: Autonomous Knowledge Daemon',
				description: 'Background worker untuk auto-tagging, wikilink injection, dan weekly executive briefing.',
				durationHrs: 2,
				slugs: ['claude-second-brain-daemon'],
			},
		];

		return partMeta.map((pm) => ({
			partNumber: pm.partNumber,
			title: pm.title,
			description: pm.description,
			durationHrs: pm.durationHrs,
			projects: projects.filter((p) => pm.slugs.includes(p.slug)),
		}));
	}

	// Default: partition into Parts of 1-2 projects each
	const parts: any[] = [];
	const chunkSize = projects.length > 3 ? 2 : 1;
	let partIndex = 1;
	for (let i = 0; i < projects.length; i += chunkSize) {
		const chunk = projects.slice(i, i + chunkSize);
		parts.push({
			partNumber: partIndex,
			title: `Part ${partIndex}: Core Implementation & Deliverables`,
			description: `Master hands-on milestones: ${chunk.map((c) => c.title).join(', ')}`,
			durationHrs: chunk.length * 3,
			projects: chunk,
		});
		partIndex++;
	}

	return parts;
}
