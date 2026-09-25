/**
 * Academic Flat 1200x630 OpenGraph SVG Card Generator
 * Strictly follows NextWork design standards:
 * - Zero blur, zero gradient, crisp borders (#0f172a, #ded8cc, #1e3a5f)
 * - Academic typography & high contrast hierarchy
 * - Optimized for social previews on LinkedIn, Twitter, Discord, WhatsApp
 */

function escapeXml(unsafe: string): string {
	return (unsafe || '')
		.replace(/&/g, '&amp;')
		.replace(/</g, '&lt;')
		.replace(/>/g, '&gt;')
		.replace(/"/g, '&quot;')
		.replace(/'/g, '&apos;');
}

export function generatePowOgCard(opts: {
	title: string;
	candidateName: string;
	candidateHandle: string;
	defenseScore?: number;
	skills?: string[];
	docId: string;
	issuedDate?: string;
}): string {
	const title = escapeXml(opts.title || 'Verified Engineering Proof of Work');
	const name = escapeXml(opts.candidateName || 'Verified Builder');
	const handle = escapeXml(opts.candidateHandle ? `@${opts.candidateHandle}` : '@builder');
	const docId = escapeXml(opts.docId);
	const date = escapeXml(opts.issuedDate || '2026-09-25');
	const score = opts.defenseScore !== undefined && opts.defenseScore !== null ? Math.round(opts.defenseScore) : 85;
	const skills = (opts.skills || ['Distributed Systems', 'Cloudflare Workers', 'TypeScript']).slice(0, 4);

	let skillsSvg = '';
	let currentX = 80;
	for (const skill of skills) {
		const s = escapeXml(skill);
		const pillWidth = Math.max(80, s.length * 9 + 28);
		skillsSvg += `
			<rect x="${currentX}" y="440" width="${pillWidth}" height="38" rx="4" fill="#ffffff" stroke="#ded8cc" stroke-width="2" />
			<text x="${currentX + pillWidth / 2}" y="464" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="14" font-weight="700" fill="#1e3a5f">${s}</text>
		`;
		currentX += pillWidth + 14;
	}

	return `<?xml version="1.0" encoding="UTF-8"?>
<svg width="1200" height="630" viewBox="0 0 1200 630" xmlns="http://www.w3.org/2000/svg">
	<!-- Background Frame -->
	<rect width="1200" height="630" fill="#f8f6f1" />
	<rect x="24" y="24" width="1152" height="582" fill="#ffffff" stroke="#ded8cc" stroke-width="3" rx="0" />
	<rect x="36" y="36" width="1128" height="558" fill="none" stroke="#0f172a" stroke-width="2" />

	<!-- Top Header Bar -->
	<rect x="36" y="36" width="1128" height="60" fill="#1e3a5f" />
	<text x="60" y="73" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="16" font-weight="800" fill="#ffffff" letter-spacing="2">NEXTWORK // VERIFIED PROOF OF WORK</text>
	<rect x="990" y="50" width="150" height="32" fill="#2d7a4f" />
	<text x="1065" y="71" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="13" font-weight="800" fill="#ffffff">EDGE VERIFIED</text>

	<!-- Main Content Area -->
	<g transform="translate(80, 150)">
		<text x="0" y="0" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="14" font-weight="800" fill="#a63d40" letter-spacing="1.5">RECRUITER AUDITABLE DOSSIER</text>
		
		<!-- Document Title -->
		<text x="0" y="55" font-family="Georgia, Cambria, 'Times New Roman', serif" font-size="38" font-weight="800" fill="#0f172a">
			${title.length > 48 ? title.slice(0, 48) + '...' : title}
		</text>

		<!-- Author Info Row -->
		<g transform="translate(0, 110)">
			<rect x="0" y="0" width="56" height="56" fill="#1e3a5f" stroke="#0f172a" stroke-width="2" />
			<text x="28" y="36" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="22" font-weight="800" fill="#ffffff">${name.slice(0, 1).toUpperCase()}</text>
			
			<text x="74" y="24" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="22" font-weight="700" fill="#0f172a">${name}</text>
			<text x="74" y="48" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="15" font-weight="600" fill="#475569">${handle}</text>
		</g>
	</g>

	<!-- Score & Verification Box -->
	<g transform="translate(880, 170)">
		<rect x="0" y="0" width="240" height="150" fill="#f8f6f1" stroke="#0f172a" stroke-width="2" />
		<rect x="0" y="0" width="240" height="32" fill="#0f172a" />
		<text x="120" y="22" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="12" font-weight="800" fill="#ffffff" letter-spacing="1">DEFENSE SCORE</text>
		<text x="120" y="95" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="54" font-weight="900" fill="#2d7a4f">${score}<tspan font-size="24" font-weight="700" fill="#64748b">/100</tspan></text>
		<text x="120" y="130" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="12" font-weight="700" fill="#0f172a">PASS WITH HONORS</text>
	</g>

	<!-- Skills Pills -->
	<text x="80" y="420" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="12" font-weight="800" fill="#64748b" letter-spacing="1.5">VERIFIED CAPABILITIES &amp; ARCHITECTURE</text>
	${skillsSvg}

	<!-- Footer Bar -->
	<line x1="80" y1="520" x2="1120" y2="520" stroke="#ded8cc" stroke-width="2" />
	<text x="80" y="555" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="14" font-weight="600" fill="#64748b">
		DOC ID: <tspan font-weight="800" fill="#0f172a">${docId}</tspan> | ISSUED: <tspan font-weight="800" fill="#0f172a">${date}</tspan>
	</text>
	<text x="1120" y="555" text-anchor="end" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="14" font-weight="700" fill="#1e3a5f">
		nextwork.ant-joshua.my.id
	</text>
</svg>`;
}

export function generateCertOgCard(opts: {
	title: string;
	trackTitle: string;
	candidateName: string;
	certificateNumber: string;
	score?: number;
	skills?: string[];
	issuedAt?: string;
}): string {
	const title = escapeXml(opts.title || 'Specialization Certificate');
	const trackTitle = escapeXml(opts.trackTitle || 'Applied AI Curriculum');
	const name = escapeXml(opts.candidateName || 'Verified Builder');
	const certNum = escapeXml(opts.certificateNumber || 'NW-2026-001');
	const date = escapeXml(opts.issuedAt ? opts.issuedAt.slice(0, 10) : '2026-09-25');
	const score = opts.score || 90;
	const skills = (opts.skills || ['Cloud Architecture', 'TypeScript', 'MCP Protocol']).slice(0, 4);

	let skillsSvg = '';
	let currentX = 80;
	for (const skill of skills) {
		const s = escapeXml(skill);
		const pillWidth = Math.max(80, s.length * 9 + 28);
		skillsSvg += `
			<rect x="${currentX}" y="440" width="${pillWidth}" height="38" rx="4" fill="#ffffff" stroke="#ded8cc" stroke-width="2" />
			<text x="${currentX + pillWidth / 2}" y="464" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="14" font-weight="700" fill="#1e3a5f">${s}</text>
		`;
		currentX += pillWidth + 14;
	}

	return `<?xml version="1.0" encoding="UTF-8"?>
<svg width="1200" height="630" viewBox="0 0 1200 630" xmlns="http://www.w3.org/2000/svg">
	<!-- Background Frame -->
	<rect width="1200" height="630" fill="#f8f6f1" />
	<rect x="24" y="24" width="1152" height="582" fill="#ffffff" stroke="#b8860b" stroke-width="4" />
	<rect x="36" y="36" width="1128" height="558" fill="none" stroke="#0f172a" stroke-width="2" />

	<!-- Top Header Bar -->
	<rect x="36" y="36" width="1128" height="60" fill="#0f172a" />
	<text x="60" y="73" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="16" font-weight="800" fill="#ffffff" letter-spacing="2">NEXTWORK // OFFICIAL SPECIALIZATION CREDENTIAL</text>
	<rect x="960" y="50" width="180" height="32" fill="#b8860b" />
	<text x="1050" y="71" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="13" font-weight="800" fill="#ffffff">OFFICIALLY ISSUED</text>

	<!-- Main Content Area -->
	<g transform="translate(80, 140)">
		<text x="0" y="0" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="14" font-weight="800" fill="#b8860b" letter-spacing="2">CERTIFICATE OF SPECIALIZATION</text>
		
		<text x="0" y="50" font-family="Georgia, Cambria, 'Times New Roman', serif" font-size="36" font-weight="800" fill="#0f172a">
			${title.length > 50 ? title.slice(0, 50) + '...' : title}
		</text>
		<text x="0" y="85" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="18" font-weight="600" fill="#475569">
			Track: ${trackTitle}
		</text>

		<!-- Recipient Info -->
		<g transform="translate(0, 130)">
			<text x="0" y="0" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="13" font-weight="700" fill="#64748b">AWARDED TO</text>
			<text x="0" y="36" font-family="Georgia, Cambria, 'Times New Roman', serif" font-size="34" font-weight="900" fill="#1e3a5f">${name}</text>
		</g>
	</g>

	<!-- Official Seal & Score -->
	<g transform="translate(880, 160)">
		<circle cx="120" cy="90" r="75" fill="#f8f6f1" stroke="#b8860b" stroke-width="4" />
		<circle cx="120" cy="90" r="66" fill="none" stroke="#0f172a" stroke-width="1.5" stroke-dasharray="4 3" />
		<text x="120" y="65" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="11" font-weight="800" fill="#0f172a">NEXTWORK</text>
		<text x="120" y="102" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="34" font-weight="900" fill="#2d7a4f">${score}%</text>
		<text x="120" y="125" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="10" font-weight="800" fill="#b8860b">DEFENSE VERIFIED</text>
	</g>

	<!-- Skills Pills -->
	<text x="80" y="420" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="12" font-weight="800" fill="#64748b" letter-spacing="1.5">VERIFIED DOMAIN COMPETENCIES</text>
	${skillsSvg}

	<!-- Footer Bar -->
	<line x1="80" y1="520" x2="1120" y2="520" stroke="#ded8cc" stroke-width="2" />
	<text x="80" y="555" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="14" font-weight="600" fill="#64748b">
		SERIAL: <tspan font-weight="800" fill="#0f172a">${certNum}</tspan> | ISSUED: <tspan font-weight="800" fill="#0f172a">${date}</tspan>
	</text>
	<text x="1120" y="555" text-anchor="end" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="14" font-weight="700" fill="#1e3a5f">
		rpl-ai-curriculum.couple-romance.workers.dev
	</text>
</svg>`;
}

export function generatePortfolioOgCard(opts: {
	name: string;
	username: string;
	headline?: string;
	totalXp?: number;
	verifiedDocsCount?: number;
	skills?: string[];
}): string {
	const name = escapeXml(opts.name || 'Verified Builder');
	const username = escapeXml(opts.username ? `@${opts.username}` : '@builder');
	const headline = escapeXml(opts.headline || 'Full-Stack Software Engineer & Edge Architect');
	const xp = opts.totalXp || 0;
	const docsCount = opts.verifiedDocsCount || 0;
	const skills = (opts.skills || ['Full-Stack', 'Cloudflare Workers', 'D1 SQLite', 'TypeScript']).slice(0, 4);

	let skillsSvg = '';
	let currentX = 80;
	for (const skill of skills) {
		const s = escapeXml(skill);
		const pillWidth = Math.max(80, s.length * 9 + 28);
		skillsSvg += `
			<rect x="${currentX}" y="440" width="${pillWidth}" height="38" rx="4" fill="#ffffff" stroke="#ded8cc" stroke-width="2" />
			<text x="${currentX + pillWidth / 2}" y="464" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="14" font-weight="700" fill="#1e3a5f">${s}</text>
		`;
		currentX += pillWidth + 14;
	}

	return `<?xml version="1.0" encoding="UTF-8"?>
<svg width="1200" height="630" viewBox="0 0 1200 630" xmlns="http://www.w3.org/2000/svg">
	<!-- Background Frame -->
	<rect width="1200" height="630" fill="#f8f6f1" />
	<rect x="24" y="24" width="1152" height="582" fill="#ffffff" stroke="#ded8cc" stroke-width="3" />
	<rect x="36" y="36" width="1128" height="558" fill="none" stroke="#0f172a" stroke-width="2" />

	<!-- Top Header Bar -->
	<rect x="36" y="36" width="1128" height="60" fill="#1e3a5f" />
	<text x="60" y="73" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="16" font-weight="800" fill="#ffffff" letter-spacing="2">NEXTWORK // VERIFIED BUILDER PROFILE</text>
	<rect x="980" y="50" width="160" height="32" fill="#0f172a" />
	<text x="1060" y="71" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="13" font-weight="800" fill="#ffffff">PROVEN TALENT</text>

	<!-- Main Content Area -->
	<g transform="translate(80, 150)">
		<text x="0" y="0" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="14" font-weight="800" fill="#a63d40" letter-spacing="1.5">VERIFIED ENGINEERING TALENT</text>
		
		<text x="0" y="60" font-family="Georgia, Cambria, 'Times New Roman', serif" font-size="44" font-weight="900" fill="#0f172a">${name}</text>
		<text x="0" y="95" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="18" font-weight="700" fill="#1e3a5f">${username}</text>

		<text x="0" y="145" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="20" font-weight="600" fill="#475569">
			${headline}
		</text>
	</g>

	<!-- Metric Counters -->
	<g transform="translate(840, 160)">
		<rect x="0" y="0" width="130" height="110" fill="#f8f6f1" stroke="#0f172a" stroke-width="2" />
		<text x="65" y="45" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="34" font-weight="900" fill="#1e3a5f">${xp}</text>
		<text x="65" y="85" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="11" font-weight="800" fill="#64748b">TOTAL XP</text>

		<rect x="150" y="0" width="130" height="110" fill="#f8f6f1" stroke="#0f172a" stroke-width="2" />
		<text x="215" y="45" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif" font-size="34" font-weight="900" fill="#2d7a4f">${docsCount}</text>
		<text x="215" y="85" text-anchor="middle" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="11" font-weight="800" fill="#64748b">PROOFS</text>
	</g>

	<!-- Skills Pills -->
	<text x="80" y="420" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="12" font-weight="800" fill="#64748b" letter-spacing="1.5">PRODUCTION-PROVEN DOMAIN COMPETENCIES</text>
	${skillsSvg}

	<!-- Footer Bar -->
	<line x1="80" y1="520" x2="1120" y2="520" stroke="#ded8cc" stroke-width="2" />
	<text x="80" y="555" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="14" font-weight="600" fill="#64748b">
		AUDITABLE VIA NEXTWORK TALENT DIRECTORY
	</text>
	<text x="1120" y="555" text-anchor="end" font-family="-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, monospace" font-size="14" font-weight="700" fill="#1e3a5f">
		nextwork.ant-joshua.my.id
	</text>
</svg>`;
}
