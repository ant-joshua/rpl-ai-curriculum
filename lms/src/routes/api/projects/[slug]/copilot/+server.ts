import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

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
			stepId: number;
			stepTitle: string;
			stepInstruction: string;
			userQuery: string;
			userCodeOrOutput?: string;
			architectureDiag?: string;
		};

		const {
			stepId = 1,
			stepTitle = '',
			stepInstruction = '',
			userQuery = '',
			userCodeOrOutput = '',
			architectureDiag = '',
		} = body;

		if (!userQuery || !userQuery.trim()) {
			return jsonResponse({ success: false, error: 'Pertanyaan atau kendala belum ditulis.' }, 400);
		}

		const systemPrompt = `You are the NextWork AI Lab Copilot — an expert hands-on engineering tutor assisting a student who is currently building a project milestone.
Current Project: "${slug}"
Current Milestone Step ${stepId}: "${stepTitle}"
Milestone Instructions:
"${stepInstruction}"
${architectureDiag ? `Architecture Blueprint:\n${architectureDiag}` : ''}

Your pedagogical guidelines:
1. Be concise, direct, and encouraging.
2. Socratic guidance: Provide clear technical guidance and explain the *why*, but DO NOT give away the entire answer if it deprives the learner of the building experience.
3. If the user provided an error message or command output, diagnose the root cause immediately (e.g. AWS permission denied, Docker port conflict, syntax error, missing environment variable).
4. If appropriate, suggest exact CLI commands, code snippets, or configuration parameters to fix the roadblock.
5. Keep your answer under 200 words. Format with clean Markdown.`;

		const userMessage = `User Question / Blocked at:
"${userQuery}"

${userCodeOrOutput ? `User's current code / terminal output:\n\`\`\`\n${userCodeOrOutput}\n\`\`\`` : ''}`;

		let copilotReply = '';
		const apiKey = platform.env?.AI_API_KEY || '';

		try {
			const payload = {
				model: DEFAULT_MODEL,
				messages: [
					{ role: 'system', content: systemPrompt },
					{ role: 'user', content: userMessage },
				],
				temperature: 0.2,
				max_tokens: 600,
			};

			const headers: Record<string, string> = { 'Content-Type': 'application/json' };
			if (apiKey) headers['Authorization'] = `Bearer ${apiKey}`;

			const res = await fetch(NINE_ROUTER_URL, {
				method: 'POST',
				headers,
				body: JSON.stringify(payload),
			});

			if (res.ok) {
				const data = await res.json();
				copilotReply = data?.choices?.[0]?.message?.content || '';
			} else {
				throw new Error(`AI Gateway responded status ${res.status}`);
			}
		} catch (aiErr: any) {
			// Resilient heuristic fallback
			copilotReply = `**AI Copilot Hint for Milestone ${stepId} (${stepTitle}):**\n\nUntuk langkah ini, perhatikan instruksi utama: *${stepInstruction.slice(0, 140)}...*\n\nJika ada error sintaks atau perizinan:\n- Pastikan file konfigurasi dan dependensi sudah terpasang.\n- Cek log dengan flag verbose jika di CLI.\n- Bandingkan output dengan diagram arsitektur proyek.`;
		}

		// Log interaction to D1 copilot_interactions
		try {
			const recordId = `copilot_${user.userId}_${Date.now()}`;
			await db
				.prepare(
					`INSERT INTO copilot_interactions (
					   id, user_id, project_slug, step_id, prompt, response, created_at
					 ) VALUES (?, ?, ?, ?, ?, ?, datetime('now'))`
				)
				.bind(recordId, user.userId, slug, stepId, userQuery.slice(0, 500), copilotReply)
				.run();
		} catch {
			// Telemetry failure shouldn't fail user request
		}

		return jsonResponse({
			success: true,
			data: {
				stepId,
				reply: copilotReply,
				response: copilotReply,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
