import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ params, platform }: { params: { id: string }; platform: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const jobId = params.id;
		const job = await db
			.prepare(
				`SELECT j.*,
					(SELECT COUNT(*) FROM job_applications a WHERE a.job_id = j.id) as applications_count
				 FROM job_postings j
				 WHERE j.id = ? OR j.slug = ?`
			)
			.bind(jobId, jobId)
			.first();

		if (!job) {
			return jsonResponse({ success: false, error: 'Lowongan pekerjaan tidak ditemukan.' }, 404);
		}

		let skills: string[] = [];
		try {
			skills = JSON.parse(job.required_skills || '[]');
		} catch {
			skills = [];
		}

		return jsonResponse({
			success: true,
			data: {
				...job,
				required_skills: skills
			}
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
