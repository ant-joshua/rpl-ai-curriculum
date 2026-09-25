import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ platform, url }: { platform: any; url: URL }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const jobId = url.searchParams.get('job_id');
		const status = url.searchParams.get('status');

		let query = `
			SELECT 
				a.id,
				a.job_id,
				a.candidate_id,
				a.pow_document_id,
				a.defense_score,
				a.cover_note,
				a.recruiter_notes,
				a.interview_time,
				a.interview_link,
				a.status,
				a.created_at,
				a.updated_at,
				j.title AS job_title,
				j.company_name,
				j.slug AS job_slug,
				j.location_type,
				u.display_name AS candidate_name,
				u.username AS candidate_username,
				u.avatar_url AS candidate_avatar,
				u.headline AS candidate_headline,
				p.title AS pow_title,
				p.project_slug AS pow_project_slug,
				p.sha256_hash AS pow_sha256
			FROM job_applications a
			JOIN job_postings j ON a.job_id = j.id
			LEFT JOIN users u ON a.candidate_id = u.id
			LEFT JOIN portfolio_documents p ON a.pow_document_id = p.id
			WHERE 1=1
		`;

		const params: any[] = [];
		if (jobId) {
			query += ' AND a.job_id = ?';
			params.push(jobId);
		}
		if (status) {
			query += ' AND a.status = ?';
			params.push(status);
		}

		query += ' ORDER BY a.created_at DESC';

		const stmt = params.length > 0 ? db.prepare(query).bind(...params) : db.prepare(query);
		const { results } = await stmt.all();

		// Fetch all active jobs for dropdown filter
		const { results: jobs } = await db.prepare('SELECT id, title, company_name, slug FROM job_postings ORDER BY created_at DESC').all();

		return jsonResponse({
			success: true,
			data: results || [],
			jobs: jobs || []
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
