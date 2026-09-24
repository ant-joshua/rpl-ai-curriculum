import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

async function fetchSourceProject(db: any, slug: string, origin: string) {
	const customProj = (await db
		.prepare('SELECT * FROM custom_projects WHERE slug = ?')
		.bind(slug)
		.first()) as any;

	if (customProj) {
		return {
			slug: customProj.slug,
			title: customProj.title,
			description: customProj.description,
			category: customProj.category,
			difficulty: customProj.difficulty,
			timeEstimate: customProj.time_estimate,
			techs: JSON.parse(customProj.techs || '[]'),
			architectureDiag: customProj.architecture_diag,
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
		const origin = new URL(request.url).origin;
		const project = await fetchSourceProject(db, params.slug, origin);

		if (!project) {
			return jsonResponse({ success: false, error: 'Source project not found' }, 404);
		}

		// Count existing forks
		const forkCountResult = (await db
			.prepare('SELECT COUNT(*) as count FROM project_forks WHERE source_slug = ?')
			.bind(params.slug)
			.first()) as any;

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
					stepCount: (project.steps || []).length,
				},
				forkCount: forkCountResult?.count || 0,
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
		const origin = new URL(request.url).origin;
		const source = await fetchSourceProject(db, params.slug, origin);

		if (!source) {
			return jsonResponse({ success: false, error: 'Source project not found' }, 404);
		}

		const body = (await request.json().catch(() => ({}))) as {
			targetStack: string;
			customPrompt?: string;
		};

		const { targetStack, customPrompt = '' } = body;
		if (!targetStack || !targetStack.trim()) {
			return jsonResponse({ success: false, error: 'Target tech stack must be specified.' }, 400);
		}

		const cleanStack = targetStack.trim();
		const now = new Date().toISOString();
		const randomSuffix = Math.random().toString(36).substring(2, 6);
		const sanitizedStackSlug = cleanStack
			.toLowerCase()
			.replace(/[^a-z0-9]+/g, '-')
			.replace(/^-+|-+$/g, '');
		const forkedSlug = `${source.slug}-fork-${sanitizedStackSlug}-${randomSuffix}`.slice(0, 60);

		// Prompt AI to remix architecture & steps to the target stack
		const aiPrompt = `You are a Principal Solutions Architect adapting an existing hands-on project to a new target technology stack.

ORIGINAL PROJECT:
Title: "${source.title}"
Category: "${source.category}"
Current Techs: ${(source.techs || []).join(', ')}
Original Steps count: ${(source.steps || []).length}
Original Architecture:
${source.architectureDiag || ''}

TARGET TECH STACK: "${cleanStack}"
CUSTOM USER INSTRUCTIONS: "${customPrompt}"

Transform this project completely into the target stack while preserving the real-world business scenario and hands-on learning rigor.
Generate:
1. "title": A catchy title reflecting the new stack (e.g. "${source.title} (Ported to ${cleanStack})")
2. "description": 2-3 sentences explaining the remixed architecture.
3. "techs": Array of 3-5 technology strings.
4. "architectureDiag": An ASCII box diagram illustrating the new flow.
5. "steps": An array of 4-6 sequential milestone objects. Each milestone object must have:
   - "id": number (1, 2, 3...)
   - "title": string
   - "instruction": markdown string with clear command line or configuration steps.
   - "starterCode": string or configuration snippet.
   - "hint": string
   - "expectedElements": array of string keywords to verify completion.

Output ONLY valid JSON matching this structure:
{
  "title": "<string>",
  "description": "<string>",
  "techs": ["<string>", "<string>"],
  "architectureDiag": "<string ASCII diagram>",
  "steps": [ ... ]
}`;

		let remixed = {
			title: `${source.title} (${cleanStack} Edition)`,
			description: `Adapted from ${source.title} using ${cleanStack}. Focus on modern cloud-native deployment patterns and fault isolation.`,
			techs: [cleanStack, 'Docker', 'Git'],
			architectureDiag: `+---------------------------------------+
|          CLIENT / EDGE GATEWAY        |
+---------------------------------------+
                   |
                   v
+---------------------------------------+
|       ${cleanStack.toUpperCase()} RUNTIME      |
+---------------------------------------+
                   |
                   v
+---------------------------------------+
|          DATA / STORAGE LAYER         |
+---------------------------------------+`,
			steps: (source.steps || []).map((s: any, idx: number) => ({
				id: idx + 1,
				title: `${s.title} [${cleanStack}]`,
				instruction: `Porting ${s.title} to ${cleanStack}. Follow best practices for cloud-native configurations and environment variables.\n\n${s.instruction}`,
				starterCode: s.starterCode || '',
				hint: s.hint || 'Check documentation for standard idioms.',
				expectedElements: s.expectedElements || [cleanStack.toLowerCase()],
			})),
		};

		const apiKey = platform.env?.AI_API_KEY || '';
		try {
			const res = await fetch(NINE_ROUTER_URL, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					...(apiKey ? { Authorization: `Bearer ${apiKey}` } : {}),
				},
				body: JSON.stringify({
					model: DEFAULT_MODEL,
					messages: [
						{ role: 'system', content: 'You are an expert cloud architect. Output strict JSON only.' },
						{ role: 'user', content: aiPrompt },
					],
					temperature: 0.3,
					max_tokens: 1500,
				}),
			});

			if (res.ok) {
				const aiData = await res.json();
				const content = aiData?.choices?.[0]?.message?.content || '';
				const jsonMatch = content.match(/\{[\s\S]*\}/);
				if (jsonMatch) {
					const parsed = JSON.parse(jsonMatch[0]);
					if (parsed.title && Array.isArray(parsed.steps) && parsed.steps.length > 0) {
						remixed = {
							title: parsed.title,
							description: parsed.description || remixed.description,
							techs: Array.isArray(parsed.techs) ? parsed.techs : remixed.techs,
							architectureDiag: parsed.architectureDiag || remixed.architectureDiag,
							steps: parsed.steps,
						};
					}
				}
			}
		} catch (aiErr) {
			console.error('Fork remix AI error:', aiErr);
		}

		const customProjectId = `cust_${user.userId}_${forkedSlug}`;

		// Insert into custom_projects
		await db
			.prepare(
				`INSERT INTO custom_projects (
				   id, user_id, slug, title, description, category, difficulty, time_estimate, techs, architecture_diag, steps, is_generated, is_public, created_at
				 ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, 1, ?)`
			)
			.bind(
				customProjectId,
				user.userId,
				forkedSlug,
				remixed.title,
				remixed.description,
				source.category || 'universal',
				source.difficulty || 'intermediate',
				source.timeEstimate || '2-3 hours',
				JSON.stringify(remixed.techs),
				remixed.architectureDiag,
				JSON.stringify(remixed.steps),
				now
			)
			.run();

		// Record fork relationship
		const forkId = `fork_${Date.now()}_${randomSuffix}`;
		await db
			.prepare(
				`INSERT INTO project_forks (
				   id, user_id, source_slug, forked_slug, target_stack, remix_notes, created_at
				 ) VALUES (?, ?, ?, ?, ?, ?, ?)`
			)
			.bind(forkId, user.userId, source.slug, forkedSlug, cleanStack, customPrompt, now)
			.run();

		return jsonResponse({
			success: true,
			data: {
				forkedSlug,
				title: remixed.title,
				stepsCount: remixed.steps.length,
				techs: remixed.techs,
				projectUrl: `/projects/${forkedSlug}`,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
