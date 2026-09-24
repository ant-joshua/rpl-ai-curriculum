import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

export const POST = async ({ params, request, platform }: any) => {
	try {
		const db = getDB(platform);
		if (!db) return jsonResponse({ success: false, error: 'Database unavailable' }, 503);

		const user = await getProjectUser(request, platform);
		const { slug } = params;
		const body = await request.json();
		const { selectedCauseId, remediationPatch } = body;

		if (!selectedCauseId) {
			return jsonResponse({ success: false, error: 'Pilih hipotesis akar masalah (root cause).' }, 400);
		}

		const drill = (await db
			.prepare('SELECT * FROM sre_incident_drills WHERE slug = ?')
			.bind(slug)
			.first()) as any;

		if (!drill) {
			return jsonResponse({ success: false, error: 'Drill not found' }, 404);
		}

		const options = JSON.parse(drill.root_cause_options || '[]');
		const matchedOption = options.find((o: any) => o.id === selectedCauseId);
		const isCorrectCause = matchedOption && matchedOption.correct === true;

		if (!isCorrectCause) {
			return jsonResponse({
				success: false,
				resolved: false,
				message: 'Diagnosa kurang tepat. Periksa kembali korelasi antara lonjakan latency di metrics dan log error yang mendahului kegagalan probe.',
				hint: 'Perhatikan pesan error seputar resource pool atau middleware preflight.',
			});
		}

		// AI Post-Mortem Generation
		let postMortem = `## 📋 Incident Post-Mortem (Blameless)\n\n**Incident:** ${drill.title}\n**Severity:** ${drill.severity}\n**Resolution Status:** Resolved\n\n### 🔍 Root Cause Identification\n${matchedOption.label}\n\n### 🛠️ Remediation Applied\n${remediationPatch || 'Penerapan graceful connection handling & timeout safeguard.'}\n\n### 🛡️ Preventative Measures\n${drill.solution_guide}`;

		try {
			const aiPrompt = `Sebagai Principal SRE Engineer, buat ringkasan post-mortem singkat (maksimum 4 paragraf markdown) untuk insiden berikut:
Insiden: ${drill.title}
Akar Masalah: ${matchedOption.label}
Remediasi User: ${remediationPatch || 'Perbaikan konfigurasi'}
Solusi Referensi: ${drill.solution_guide}

Format respons dengan section: Ringkasan Insiden, Dampak Pengguna, Mitigasi Jangka Panjang. Bahasa Indonesia profesional.`;

			const aiRes = await fetch(NINE_ROUTER_URL, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					Authorization: 'Bearer [REDACTED]',
				},
				body: JSON.stringify({
					model: DEFAULT_MODEL,
					messages: [{ role: 'user', content: aiPrompt }],
					temperature: 0.3,
					max_tokens: 600,
				}),
			});

			if (aiRes.ok) {
				const aiData = (await aiRes.json()) as any;
				const text = aiData.choices?.[0]?.message?.content;
				if (text && text.trim().length > 50) {
					postMortem = text.trim();
				}
			}
		} catch (e) {
			// Fallback to static postMortem
		}

		const attemptId = `attempt_${Date.now()}_${Math.random().toString(36).slice(2, 6)}`;
		const score = 100;

		await db
			.prepare(`
				INSERT INTO user_drill_attempts (id, user_id, drill_slug, status, selected_cause, remediation_patch, post_mortem, score)
				VALUES (?, ?, ?, 'resolved', ?, ?, ?, ?)
				ON CONFLICT(user_id, drill_slug) DO UPDATE SET
					status = 'resolved',
					selected_cause = excluded.selected_cause,
					remediation_patch = excluded.remediation_patch,
					post_mortem = excluded.post_mortem,
					score = excluded.score
			`)
			.bind(attemptId, user.userId, slug, selectedCauseId, remediationPatch || '', postMortem, score)
			.run();

		// Award XP
		const existingXp = (await db
			.prepare('SELECT xp FROM user_xp WHERE user_id = ?')
			.bind(user.userId)
			.first()) as any;

		if (existingXp) {
			await db
				.prepare('UPDATE user_xp SET xp = xp + ?, updated_at = datetime("now") WHERE user_id = ?')
				.bind(drill.xp_reward, user.userId)
				.run();
		} else {
			await db
				.prepare('INSERT INTO user_xp (user_id, xp, updated_at) VALUES (?, ?, datetime("now"))')
				.bind(user.userId, drill.xp_reward)
				.run();
		}

		return jsonResponse({
			success: true,
			resolved: true,
			xpAwarded: drill.xp_reward,
			postMortem,
			message: `🎉 Insiden berhasil dimitigasi! Anda mendapatkan +${drill.xp_reward} XP & status Production SRE.`,
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
};
