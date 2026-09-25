import { getDB } from '$lib/server/d1';
import { generatePortfolioOgCard } from '$lib/server/og';

export async function GET({
	params,
	platform,
}: {
	params: { username: string };
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const { username } = params;

		const user = await db
			.prepare('SELECT id, username, display_name, headline FROM users WHERE username = ? OR id = ?')
			.bind(username, username)
			.first<any>();

		if (!user) {
			const fallbackSvg = generatePortfolioOgCard({
				name: username || 'Verified Builder',
				username: username || 'builder',
				headline: 'Full-Stack Software Engineer & Edge Architect',
				totalXp: 500,
				verifiedDocsCount: 3,
				skills: ['TypeScript', 'Cloudflare Workers', 'D1 SQLite']
			});
			return new Response(fallbackSvg, {
				headers: {
					'Content-Type': 'image/svg+xml; charset=utf-8',
					'Cache-Control': 'public, max-age=300'
				}
			});
		}

		// Fetch stats
		const xpRow = await db
			.prepare('SELECT total_xp, level FROM user_xp WHERE user_id = ?')
			.bind(user.id)
			.first<any>();

		const docsCountRow = await db
			.prepare('SELECT COUNT(*) as count FROM portfolio_documents WHERE user_id = ? AND is_public = 1')
			.bind(user.id)
			.first<any>();

		const docSkillsRow = await db
			.prepare('SELECT skills_gained FROM portfolio_documents WHERE user_id = ? AND is_public = 1 LIMIT 3')
			.bind(user.id)
			.all<any>();

		let skillsSet = new Set<string>();
		(docSkillsRow.results || []).forEach((row: any) => {
			try {
				const list = JSON.parse(row.skills_gained || '[]');
				list.forEach((s: string) => skillsSet.add(s));
			} catch {}
		});
		if (skillsSet.size === 0) {
			['Full-Stack', 'Cloudflare Workers', 'TypeScript', 'D1 SQLite'].forEach(s => skillsSet.add(s));
		}

		const svg = generatePortfolioOgCard({
			name: user.display_name || user.username,
			username: user.username,
			headline: user.headline || 'Full-Stack Software Engineer & Edge Architect',
			totalXp: xpRow?.total_xp || 0,
			verifiedDocsCount: docsCountRow?.count || 0,
			skills: Array.from(skillsSet).slice(0, 4)
		});

		return new Response(svg, {
			headers: {
				'Content-Type': 'image/svg+xml; charset=utf-8',
				'Cache-Control': 'public, max-age=3600, s-maxage=86400'
			}
		});
	} catch (e: unknown) {
		const fallbackSvg = generatePortfolioOgCard({
			name: params.username || 'Verified Talent',
			username: params.username || 'builder',
			headline: 'Full-Stack Software Engineer',
			totalXp: 300,
			verifiedDocsCount: 1,
			skills: ['Distributed Systems', 'Edge Architecture']
		});
		return new Response(fallbackSvg, {
			headers: {
				'Content-Type': 'image/svg+xml; charset=utf-8',
				'Cache-Control': 'public, max-age=60'
			}
		});
	}
}
