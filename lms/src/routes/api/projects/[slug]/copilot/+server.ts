import { jsonResponse } from '$lib/server/d1';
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
		await getProjectUser(request, platform);
		const body = (await request.json().catch(() => ({}))) as {
			stepId?: number | string;
			stepTitle?: string;
			stepInstruction?: string;
			scenario?: string;
			userQuery?: string;
			userAttempt?: string;
			errorLog?: string;
		};

		const {
			stepId = 1,
			stepTitle = '',
			stepInstruction = '',
			scenario = '',
			userQuery = 'Beri petunjuk untuk menyelesaikan langkah ini.',
			userAttempt = '',
			errorLog = '',
		} = body;

		const systemPrompt = `You are NextWork AI Copilot, an expert cloud, systems, and full-stack architect mentor.
You are helping an engineer complete a hands-on project milestone.
Project Slug: ${params.slug}
Scenario Context: ${scenario}
Active Step (${stepId}): "${stepTitle}"
Instruction: ${stepInstruction}

Guidelines:
- Guide the student Socratically: do NOT paste the entire complete answer or full file solution unless they explicitly ask for code syntax.
- Format your response cleanly in Markdown with these 3 concise sections:
  1. 💡 **Konsep Kunci**: What architectural/technical concept is involved
  2. 🛠️ **Petunjuk Teknis / CLI**: Syntax pattern or terminal command direction
  3. ⚠️ **Perangkap Umum (Gotcha)**: What often goes wrong here
- Keep it encouraging, practical, and compact (under 300 words).
- Language: Indonesian with technical English terms.`;

		let userPrompt = `Pertanyaan / Kendala: ${userQuery}`;
		if (userAttempt.trim()) {
			userPrompt += `\n\nKode / Perintah yang sudah saya coba:\n\`\`\`\n${userAttempt}\n\`\`\``;
		}
		if (errorLog.trim()) {
			userPrompt += `\n\nPesan Error yang muncul:\n\`\`\`\n${errorLog}\n\`\`\``;
		}

		let aiReply = '';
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
						{ role: 'system', content: systemPrompt },
						{ role: 'user', content: userPrompt },
					],
					temperature: 0.6,
					max_tokens: 700,
				}),
			});

			if (res.ok) {
				const json = (await res.json()) as any;
				aiReply = json.choices?.[0]?.message?.content || '';
			}
		} catch (err) {
			console.warn('AI copilot call failed, using intelligent fallback:', err);
		}

		// Intelligent fallback if AI service unavailable
		if (!aiReply) {
			aiReply = `### 💡 Konsep Kunci
Pada langkah **"${stepTitle}"**, fokus utama adalah memastikan konfigurasi dan izin akses terhubung dengan benar sesuai skenario arsitektur.

### 🛠️ Petunjuk Teknis / CLI
- Cek dokumentasi perintah dan jalankan parameter \`--help\` atau verifikasi format JSON payload yang dibutuhkan.
- Pastikan endpoint atau resource name sudah konsisten dengan blueprint arsitektur proyek.

### ⚠️ Perangkap Umum (Gotcha)
- Perhatikan variabel lingkungan (\`ENV\`) atau role IAM/secret key yang belum terekspos.
- Pastikan syntax atau nama port tidak bentrok dengan service lain yang sedang berjalan.`;
		}

		return jsonResponse({
			success: true,
			data: {
				reply: aiReply,
				stepId,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
