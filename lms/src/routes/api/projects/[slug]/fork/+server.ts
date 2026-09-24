import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

async function fetchProject(db: any, slug: string, origin: string) {
	const customProj = (await db
		.prepare('SELECT * FROM custom_projects WHERE slug = ?')
		.bind(slug)
		.first()) as any;

	if (customProj) {
		return {
			slug: customProj.slug,
			title: customProj.title,
			description: customProj.description,
			category: customProj.category || 'universal',
			difficulty: customProj.difficulty || 'intermediate',
			timeEstimate: customProj.time_estimate || '2 jam',
			techs: JSON.parse(customProj.techs || '[]'),
			architectureDiag: customProj.architecture_diag || '',
			steps: JSON.parse(customProj.steps || '[]'),
		};
	}

	try {
		const res = await fetch(`${origin}/content/projects.json`);
		if (res.ok) {
			const staticList = (await res.json()) as any[];
			return staticList.find((p: any) => p.slug === slug);
		}
	} catch (e) {
		console.error('Failed to load static project:', e);
	}
	return null;
}

export async function GET({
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
		const { slug } = params;

		const origin = new URL(request.url).origin;
		const project = await fetchProject(db, slug, origin);

		if (!project) {
			return jsonResponse({ success: false, error: 'Project not found' }, 404);
		}

		// Query existing forks
		const forksCountRes = (await db
			.prepare('SELECT COUNT(*) as count FROM project_forks WHERE source_slug = ?')
			.bind(slug)
			.first()) as any;

		const userForks = (await db
			.prepare('SELECT * FROM project_forks WHERE source_slug = ? AND user_id = ? ORDER BY created_at DESC')
			.bind(slug, user.userId)
			.all()) as any;

		return jsonResponse({
			success: true,
			data: {
				project: {
					slug: project.slug,
					title: project.title,
					description: project.description,
					category: project.category,
					difficulty: project.difficulty,
					timeEstimate: project.timeEstimate,
					techs: project.techs,
					architectureDiag: project.architectureDiag,
					stepsCount: (project.steps || []).length,
				},
				forksCount: forksCountRes?.count || 0,
				userForks: (userForks?.results || []).map((f: any) => ({
					id: f.id,
					forkedSlug: f.forked_slug,
					targetStack: f.target_stack,
					createdAt: f.created_at,
					url: `/projects/${f.forked_slug}`,
				})),
			},
		});
	} catch (err: any) {
		console.error('Fork GET error:', err);
		return jsonResponse({ success: false, error: err.message || 'Internal server error' }, 500);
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
		const { slug } = params;

		const body = (await request.json().catch(() => ({}))) as {
			targetStack?: string;
			customPrompt?: string;
		};

		const { targetStack, customPrompt = '' } = body;
		if (!targetStack || !targetStack.trim()) {
			return jsonResponse({ success: false, error: 'Target tech stack is required.' }, 400);
		}

		const origin = new URL(request.url).origin;
		const project = await fetchProject(db, slug, origin);

		if (!project) {
			return jsonResponse({ success: false, error: 'Source project not found.' }, 404);
		}

		// AI Prompt to remix project to the target stack
		const systemPrompt = `You are a Principal Software Architect and Tech Stack Remixer.
Remix the given software engineering project into the requested target technology stack.
Keep the core business problem and architecture intent, but adapt every tool, command, configuration, and verification step to the new tech stack.

Required JSON Output Schema:
{
  "title": "String (Remixed project title mentioning target stack)",
  "description": "String (Clear summary of this remixed implementation)",
  "category": "String (cloud, cybersecurity, ai, devops, software, or data)",
  "difficulty": "String (beginner, intermediate, or advanced)",
  "timeEstimate": "String",
  "techs": ["String", "String", ...],
  "architectureDiag": "String (Clean text diagram showing data flow in new stack, e.g. Client -> Edge -> Target DB)",
  "steps": [
    {
      "id": 1,
      "title": "String",
      "instruction": "Detailed markdown explanation with code/config snippets for the new stack",
      "expectedElements": ["key_term_or_code_symbol", ...],
      "hint": "Practical hint or CLI command"
    }
  ],
  "remixNotes": "String (1-2 sentences highlighting why this stack was chosen and its trade-offs)"
}

Output ONLY valid JSON. No conversational fluff or markdown formatting around the JSON.`;

		const userPrompt = `Source Project:
Title: ${project.title}
Original Techs: ${(project.techs || []).join(', ')}
Original Architecture: ${project.architectureDiag || 'N/A'}
Original Description: ${project.description}

Target Tech Stack to Remix into:
${targetStack.trim()}

Additional Instructions:
${customPrompt.trim() || 'Ensure production-grade idiomatic patterns for this target stack.'}`;

		let remixedProject: any = null;

		try {
			const aiRes = await fetch(NINE_ROUTER_URL, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					model: DEFAULT_MODEL,
					messages: [
						{ role: 'system', content: systemPrompt },
						{ role: 'user', content: userPrompt },
					],
					temperature: 0.3,
					response_format: { type: 'json_object' },
				}),
			});

			if (aiRes.ok) {
				const aiData = (await aiRes.json()) as any;
				const contentStr = aiData.choices?.[0]?.message?.content || '{}';
				remixedProject = JSON.parse(contentStr.replace(/```json/g, '').replace(/```/g, '').trim());
			}
		} catch (aiErr) {
			console.error('9router remix AI call error:', aiErr);
		}

		// Fallback if AI fails
		if (!remixedProject || !remixedProject.title) {
			const stackTokens = targetStack.split(/[\s+,/]+/).filter(Boolean);
			remixedProject = {
				title: `${project.title} (${targetStack})`,
				description: `Remixed version of ${project.title} porting implementation to ${targetStack}. ${project.description}`,
				category: project.category || 'software',
				difficulty: project.difficulty || 'intermediate',
				timeEstimate: project.timeEstimate || '2-3 jam',
				techs: stackTokens.length > 0 ? stackTokens : ['Edge', 'Container', 'Cloud'],
				architectureDiag: `Client -> ${targetStack} -> Datastore`,
				steps: (project.steps || []).map((s: any, idx: number) => ({
					id: idx + 1,
					title: `${s.title} (${targetStack})`,
					instruction: `Adapt step for ${targetStack}:\n\n${s.instruction || ''}`,
					expectedElements: s.expectedElements || [stackTokens[0] || 'config'],
					hint: `Implement using ${targetStack} idioms and best practices.`,
				})),
				remixNotes: `Ported directly to ${targetStack}.`,
			};
		}

		// Generate unique slug
		const sanitizedStack = targetStack.toLowerCase().replace(/[^a-z0-9]+/g, '-').slice(0, 16);
		const randomSuffix = Math.random().toString(36).substring(2, 6);
		const forkedSlug = `${project.slug}-${sanitizedStack}-${randomSuffix}`;
		const newProjectId = `proj_fork_${Date.now()}_${randomSuffix}`;
		const forkRecordId = `fork_${Date.now()}_${randomSuffix}`;

		// Insert into custom_projects
		await db
			.prepare(
				`INSERT INTO custom_projects (
					id, user_id, slug, title, description, category, difficulty, time_estimate,
					techs, architecture_diag, steps, is_generated, is_public, created_at
				) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, 1, datetime('now'))`
			)
			.bind(
				newProjectId,
				user.userId,
				forkedSlug,
				remixedProject.title,
				remixedProject.description,
				remixedProject.category || 'software',
				remixedProject.difficulty || 'intermediate',
				remixedProject.timeEstimate || '2 jam',
				JSON.stringify(remixedProject.techs || []),
				remixedProject.architectureDiag || '',
				JSON.stringify(remixedProject.steps || [])
			)
			.run();

		// Record in project_forks table
		await db
			.prepare(
				`INSERT INTO project_forks (
					id, user_id, source_slug, forked_slug, target_stack, remix_notes, created_at
				) VALUES (?, ?, ?, ?, ?, ?, datetime('now'))`
			)
			.bind(
				forkRecordId,
				user.userId,
				slug,
				forkedSlug,
				targetStack.trim(),
				remixedProject.remixNotes || ''
			)
			.run();

		return jsonResponse({
			success: true,
			data: {
				projectUrl: `/projects/${forkedSlug}`,
				forkedSlug,
				targetStack,
				title: remixedProject.title,
			},
		});
	} catch (err: any) {
		console.error('Fork POST error:', err);
		return jsonResponse({ success: false, error: err.message || 'Internal server error' }, 500);
	}
}
