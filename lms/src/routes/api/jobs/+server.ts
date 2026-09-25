import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ platform, url }: { platform: any; url: URL }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const track = url.searchParams.get('track');
		const location = url.searchParams.get('location');

		let query = `
			SELECT j.*,
				(SELECT COUNT(*) FROM job_applications a WHERE a.job_id = j.id) as applications_count
			FROM job_postings j
			WHERE j.status = 'active'
		`;
		const params: any[] = [];

		if (track) {
			query += ` AND j.track_slug = ?`;
			params.push(track);
		}

		if (location) {
			query += ` AND j.location_type = ?`;
			params.push(location);
		}

		query += ` ORDER BY j.created_at DESC`;

		const stmt = db.prepare(query);
		const { results } = params.length > 0 ? await stmt.bind(...params).all() : await stmt.all();

		const formatted = (results || []).map((row: any) => {
			let skills: string[] = [];
			try {
				skills = JSON.parse(row.required_skills || '[]');
			} catch {
				skills = [];
			}
			return {
				...row,
				required_skills: skills
			};
		});

		return jsonResponse({
			success: true,
			data: formatted,
			count: formatted.length
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
