import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

function slugify(text: string): string {
	return (text || '')
		.toLowerCase()
		.replace(/[^a-z0-9]+/g, '-')
		.replace(/^-+|-+$/g, '')
		.slice(0, 50);
}

export async function POST({
	request,
	platform,
}: {
	request: Request;
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);
		const body = await request.json().catch(() => ({}));

		const title = (body.title || '').trim();
		const description = (body.description || '').trim();
		const category = (body.category || 'ai').toLowerCase();
		const level = body.level || 'Intermediate';
		const icon = body.icon || 'compass';
		const parts = Array.isArray(body.parts) ? body.parts : [];

		if (!title || title.length < 3) {
			return jsonResponse({ success: false, error: 'Judul LearnList minimal 3 karakter.' }, 400);
		}

		if (!description || description.length < 10) {
			return jsonResponse({ success: false, error: 'Deskripsi LearnList minimal 10 karakter.' }, 400);
		}

		// Extract all project slugs from parts
		const allSlugs: string[] = [];
		for (const part of parts) {
			if (Array.isArray(part.projectSlugs)) {
				for (const s of part.projectSlugs) {
					if (s && !allSlugs.includes(s)) allSlugs.push(s);
				}
			}
		}

		if (allSlugs.length === 0) {
			return jsonResponse({ success: false, error: 'Pilih minimal 1 proyek hands-on untuk dimasukkan ke roadmap.' }, 400);
		}

		const baseSlug = slugify(title) || 'custom-track';
		const uniqueSuffix = Math.random().toString(36).substring(2, 6);
		const slug = `${baseSlug}-${uniqueSuffix}`;
		const trackId = `ll-user-${Date.now().toString(36)}-${uniqueSuffix}`;

		// Total estimated hours
		const estimatedHours = parts.reduce((acc: number, p: any) => acc + (Number(p.durationHours) || 2), 0);

		// Format parts with partNumbers
		const formattedParts = parts.map((p: any, idx: number) => ({
			partNumber: idx + 1,
			title: p.title || `Part ${idx + 1}`,
			description: p.description || '',
			durationHours: Number(p.durationHours) || 2,
			projectSlugs: Array.isArray(p.projectSlugs) ? p.projectSlugs : [],
		}));

		await db
			.prepare(`
				INSERT INTO learnlists (
					id, slug, title, description, category, icon, level, 
					project_slugs, estimated_hours, is_featured, user_id, parts_json
				) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?)
			`)
			.bind(
				trackId,
				slug,
				title,
				description,
				category,
				icon,
				level,
				JSON.stringify(allSlugs),
				estimatedHours,
				user.userId,
				JSON.stringify(formattedParts)
			)
			.run();

		// Auto enroll creator in their own track
		const enrollId = `enr-${Date.now().toString(36)}-${uniqueSuffix}`;
		await db
			.prepare(`
				INSERT OR IGNORE INTO learnlist_enrollments (id, user_id, learnlist_id, status, completed_projects, progress_percent)
				VALUES (?, ?, ?, 'in_progress', '[]', 0)
			`)
			.bind(enrollId, user.userId, trackId)
			.run();

		return jsonResponse({
			success: true,
			data: {
				id: trackId,
				slug,
				title,
			},
			message: 'Custom LearnList roadmap berhasil dibuat & dipublikasikan!',
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
