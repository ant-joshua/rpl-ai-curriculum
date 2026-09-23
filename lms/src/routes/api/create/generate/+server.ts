import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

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
		const body = (await request.json().catch(() => ({}))) as {
			prompt: string;
			category?: string;
			difficulty?: string;
			timeEstimate?: string;
		};

		const { prompt, category = 'universal', difficulty = 'intermediate', timeEstimate = '1-2 jam' } = body;

		if (!prompt || !prompt.trim()) {
			return jsonResponse({ success: false, error: 'Prompt atau topik proyek wajib diisi.' }, 400);
		}

		const systemPrompt = `You are the lead architect and curriculum builder for NextWork, an industry-standard hands-on learning platform.
The user wants to learn a topic by actually building a real-world project (coding, cloud, security, AI, DevOps, data, or systems).
Your job is to generate a comprehensive, structured project syllabus in strict JSON format.

JSON schema required:
{
  "title": "String (engaging real-world project title)",
  "slug": "String (url-friendly-kebab-case)",
  "description": "String (1-2 sentences overview)",
  "category": "String (one of: 'cloud', 'cybersecurity', 'ai', 'devops', 'software', 'data', 'universal')",
  "difficulty": "String (one of: 'beginner', 'intermediate', 'advanced')",
  "timeEstimate": "String (e.g. '60 menit' or '2 jam')",
  "techs": ["String", "String", ...],
  "skills": ["String", "String", ...],
  "scenario": "String (detailed business context: what company needs this and why)",
  "architectureDiag": "String (clean text/ascii flow diagram, e.g. User -> Service -> DB)",
  "steps": [
    {
      "id": 1,
      "title": "Step 1 Title",
      "instruction": "Detailed markdown explanation of what to build and why",
      "expectedElements": ["key_term1", "key_term2"],
      "hint": "Practical tip or command to help"
    },
    ... (total 4 to 5 progressive steps)
  ]
}

Return ONLY valid JSON. No markdown backticks, no intro, no conversational text.`;

		const userMessage = `Create a hands-on project for: "${prompt}".
Category preference: ${category}.
Difficulty: ${difficulty}.
Target time: ${timeEstimate}.
Make it actionable, practical, and production-ready.`;

		let projectData: any = null;
		const apiKey = platform.env?.AI_API_KEY || '';

		const payload = {
			model: DEFAULT_MODEL,
			messages: [
				{ role: 'system', content: systemPrompt },
				{ role: 'user', content: userMessage },
			],
			temperature: 0.3,
			max_tokens: 3000,
		};

		const headers: Record<string, string> = { 'Content-Type': 'application/json' };
		if (apiKey) headers['Authorization'] = `Bearer ${apiKey}`;

		const res = await fetch(NINE_ROUTER_URL, {
			method: 'POST',
			headers,
			body: JSON.stringify(payload),
		});

		if (!res.ok) {
			const errText = await res.text();
			throw new Error(`AI Gateway error ${res.status}: ${errText.slice(0, 200)}`);
		}

		const data = await res.json();
		const rawContent = data?.choices?.[0]?.message?.content || '';

		// Extract JSON
		const jsonMatch = rawContent.match(/\{[\s\S]*\}/);
		if (!jsonMatch) {
			throw new Error('AI failed to output valid JSON project format');
		}

		projectData = JSON.parse(jsonMatch[0]);

		// Normalize slug
		const cleanSlug = (projectData.slug || prompt.toLowerCase().replace(/[^a-z0-9]+/g, '-'))
			.replace(/^-+|-+$/g, '')
			.slice(0, 50) + '-' + Math.random().toString(36).substring(2, 6);

		projectData.slug = cleanSlug;

		// Save into D1 custom_projects
		const now = new Date().toISOString();
		const customId = `cp_${user.userId}_${cleanSlug}`;

		await db
			.prepare(
				`INSERT INTO custom_projects (
				   id, user_id, slug, title, description, category,
				   difficulty, time_estimate, techs, architecture_diag,
				   steps, is_generated, is_public, created_at
				 ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, 1, ?)`
			)
			.bind(
				customId,
				user.userId,
				cleanSlug,
				projectData.title,
				projectData.description || prompt,
				projectData.category || category,
				projectData.difficulty || difficulty,
				projectData.timeEstimate || timeEstimate,
				JSON.stringify(projectData.techs || []),
				projectData.architectureDiag || '',
				JSON.stringify(projectData.steps || []),
				now
			)
			.run();

		return jsonResponse({
			success: true,
			data: {
				...projectData,
				id: customId,
				url: `/projects/${cleanSlug}`,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
