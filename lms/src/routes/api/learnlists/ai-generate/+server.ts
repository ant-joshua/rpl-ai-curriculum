import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

const AI_GATEWAY_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const MODEL = 'ocg/deepseek-v4-flash';

interface ProjectCatalogItem {
	slug: string;
	title: string;
	category: string;
	techs: string[];
	difficulty: string;
	scenario?: string;
}

export async function POST({
	request,
	platform,
}: {
	request: Request;
	platform: App.Platform;
}): Promise<Response> {
	try {
		const user = await getProjectUser(request, platform);
		const body = await request.json().catch(() => ({}));
		const prompt = (body.prompt || body.jobDescription || '').trim();

		if (!prompt || prompt.length < 5) {
			return jsonResponse({ success: false, error: 'Prompt atau Job Description minimal 5 karakter.' }, 400);
		}

		// 1. Fetch available project catalog
		let allProjects: ProjectCatalogItem[] = [];
		try {
			const baseUrl = new URL(request.url).origin;
			let pRes: Response;
			if ((platform as any)?.env?.ASSETS) {
				pRes = await (platform as any).env.ASSETS.fetch(new Request(`${baseUrl}/content/projects.json`));
			} else {
				pRes = await fetch(`${baseUrl}/content/projects.json`);
			}
			if (pRes && pRes.ok) {
				allProjects = await pRes.json();
			}
		} catch (err) {
			console.warn('Failed to fetch projects.json in ai-generate:', err);
		}

		if (allProjects.length === 0) {
			return jsonResponse({ success: false, error: 'Katalog proyek tidak ditemukan.' }, 500);
		}

		// 2. Prepare summary catalog for AI
		const catalogSummary = allProjects.map((p) => ({
			slug: p.slug,
			title: p.title,
			category: p.category,
			techs: p.techs,
		}));

		let generatedPlan: any = null;

		// 3. Try AI 9router gateway
		try {
			const systemPrompt = `You are a Principal Technical Curriculum Architect at NextWork.
The user provides a career goal or job description. Your job is to curate a highly effective 4-part hands-on LearnList roadmap by selecting existing projects from our verified catalog.

AVAILABLE PROJECTS:
${JSON.stringify(catalogSummary, null, 2)}

INSTRUCTIONS:
1. Select exactly 3 to 5 projects from the AVAILABLE PROJECTS that best prepare the user for this role.
2. Group them into 3 or 4 sequential Parts (e.g. Part 1 Foundation, Part 2 Core Engine, Part 3 Production/Scale, Part 4 Capstone).
3. Return STRICT VALID JSON only with this structure:
{
  "title": "Role-Oriented Roadmap Title (e.g. Production AI Platform Engineer)",
  "description": "2-3 sentences explaining what this track builds and the career outcome.",
  "category": "ai" | "cloud" | "devops" | "cyber" | "fullstack" | "data",
  "level": "Beginner" | "Intermediate" | "Advanced",
  "estimatedHours": number,
  "targetRole": "string (e.g. Senior AI Agent Engineer)",
  "parts": [
    {
      "partNumber": 1,
      "title": "Part 1: ...",
      "description": "Focus and objective of this stage",
      "durationHours": 2,
      "projectSlugs": ["slug-from-catalog"]
    }
  ],
  "rationale": "Short explanation of why this sequence makes the builder hireable."
}
IMPORTANT: Only use project slugs that exist in the AVAILABLE PROJECTS list! Do not invent new slugs.`;

			const aiRes = await fetch(AI_GATEWAY_URL, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					Authorization: 'Bearer [REDACTED]',
				},
				body: JSON.stringify({
					model: MODEL,
					messages: [
						{ role: 'system', content: systemPrompt },
						{ role: 'user', content: `Role / Job Description:\n${prompt}` },
					],
					temperature: 0.2,
					response_format: { type: 'json_object' },
				}),
			});

			if (aiRes.ok) {
				const aiData: any = await aiRes.json();
				const contentStr = aiData?.choices?.[0]?.message?.content || '{}';
				const parsed = JSON.parse(contentStr);
				if (parsed && Array.isArray(parsed.parts) && parsed.parts.length > 0) {
					generatedPlan = parsed;
				}
			}
		} catch (aiErr) {
			console.warn('AI Gateway request failed, falling back to local heuristic:', aiErr);
		}

		// 4. Deterministic fallback heuristic if AI fails or returns empty
		if (!generatedPlan) {
			const promptLower = prompt.toLowerCase();
			let targetCategory = 'ai';
			if (promptLower.includes('cloud') || promptLower.includes('aws') || promptLower.includes('serverless')) {
				targetCategory = 'cloud';
			} else if (promptLower.includes('devops') || promptLower.includes('sre') || promptLower.includes('kubernetes') || promptLower.includes('ci/cd')) {
				targetCategory = 'devops';
			} else if (promptLower.includes('sec') || promptLower.includes('security') || promptLower.includes('owasp') || promptLower.includes('cyber')) {
				targetCategory = 'cyber';
			} else if (promptLower.includes('data') || promptLower.includes('olap') || promptLower.includes('parquet')) {
				targetCategory = 'data';
			}

			// Score projects based on keyword matches
			const scored = allProjects.map((p) => {
				let score = p.category === targetCategory ? 3 : 0;
				const text = `${p.slug} ${p.title} ${(p.techs || []).join(' ')} ${p.scenario || ''}`.toLowerCase();
				for (const word of promptLower.split(/\W+/).filter(Boolean)) {
					if (word.length > 2 && text.includes(word)) score += 2;
				}
				return { project: p, score };
			});

			scored.sort((a, b) => b.score - a.score);
			const selected = scored.slice(0, 4).map((s) => s.project);

			generatedPlan = {
				title: `${prompt.length > 40 ? prompt.slice(0, 37) + '...' : prompt} Specialist Track`,
				description: `Jalur percepatan praktis berbasis hands-on project untuk menguasai kompetensi ${prompt}.`,
				category: targetCategory,
				level: 'Intermediate',
				estimatedHours: selected.length * 2.5,
				targetRole: prompt.slice(0, 50),
				parts: selected.map((proj, idx) => ({
					partNumber: idx + 1,
					title: `Part ${idx + 1}: ${proj.title}`,
					description: `Kuasai implementasi ${proj.techs?.slice(0, 3).join(', ') || 'teknologi inti'}.`,
					durationHours: 2.5,
					projectSlugs: [proj.slug],
				})),
				rationale: 'Kombinasi proyek ini mencakup fondasi arsitektur, testing, dan deployment siap produksi.',
			};
		}

		// Enrich project slugs with details
		const projectMap = new Map(allProjects.map((p) => [p.slug, p]));
		const enrichedParts = (generatedPlan.parts || []).map((part: any) => {
			const slugs: string[] = part.projectSlugs || [];
			const projs = slugs.map((slug) => {
				const p = projectMap.get(slug);
				return {
					slug,
					title: p?.title || slug,
					category: p?.category || generatedPlan.category,
					difficulty: p?.difficulty || 'intermediate',
					techs: p?.techs || [],
				};
			});
			return {
				...part,
				projects: projs,
			};
		});

		return jsonResponse({
			success: true,
			data: {
				...generatedPlan,
				parts: enrichedParts,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
