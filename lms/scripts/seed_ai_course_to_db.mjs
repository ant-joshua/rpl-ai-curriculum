import { readFileSync, writeFileSync, existsSync } from 'fs';
import { join } from 'path';
import { execSync } from 'child_process';

const LMS_DIR = '/home/midory/rpl-ai-curriculum/lms';
const AI_DIR = join(LMS_DIR, 'content', 'slides', 'ai-course');
const MIGRATIONS_DIR = join(LMS_DIR, 'migrations');
const DB_NAME = 'rpl-ai-lms-db';
const CLOUDFLARE_ACCOUNT_ID = '32b2efbe93d68a826eb2f250e9bb7df6';

function escapeSql(val) {
	if (val === null || val === undefined) return 'NULL';
	return "'" + String(val).replace(/'/g, "''") + "'";
}

function stripFrontmatter(text) {
	if (text.startsWith('---')) {
		const end = text.indexOf('---', 3);
		if (end !== -1) {
			return text.substring(end + 3).trim();
		}
	}
	return text.trim();
}

function extractTitle(text, fallback) {
	const match = text.match(/^#\s+(.+)$/m);
	if (match) return match[1].replace(/^[^\w\s]+/, '').trim();
	const frontMatch = text.match(/title:\s*["']?([^"'\n]+)["']?/);
	if (frontMatch) return frontMatch[1].trim();
	return fallback;
}

async function main() {
	console.log('--- Resuming Seeding AI Complete Course into D1 ---');

	const courseId = 'course-ai-complete';
	const offeringId = 'offering-ai-complete';

	// Check existing slugs in D1
	let existingSlugs = new Set();
	try {
		const checkOut = execSync(`CLOUDFLARE_ACCOUNT_ID=${CLOUDFLARE_ACCOUNT_ID} npx wrangler d1 execute ${DB_NAME} --remote --command="SELECT slug FROM content_blocks WHERE course_id = '${courseId}';" --json`, {
			cwd: LMS_DIR
		}).toString();
		const parsed = JSON.parse(checkOut);
		if (parsed[0] && parsed[0].results) {
			for (const r of parsed[0].results) {
				if (r.slug) existingSlugs.add(r.slug);
			}
		}
		console.log(`Found ${existingSlugs.size} modules already in D1.`);
	} catch (e) {
		console.warn('Could not query existing slugs:', e.message);
	}

	const orderedModules = [
		{ slug: '01-apa-itu-ai', type: 'theory', duration: 30, order: 10 },
		{ slug: '01-latihan-pengenalan-ai', type: 'exercise', duration: 45, order: 15 },
		{ slug: '02-jenis-jenis-ai', type: 'theory', duration: 35, order: 20 },
		{ slug: '02-latihan-jenis-ai', type: 'exercise', duration: 40, order: 25 },
		{ slug: '03-cara-pakai-ai', type: 'theory', duration: 30, order: 30 },
		{ slug: '03-latihan-cara-pakai', type: 'exercise', duration: 35, order: 35 },
		{ slug: '04-prompt-engineering-dasar', type: 'theory', duration: 45, order: 40 },
		{ slug: '04-latihan-prompt-dasar', type: 'exercise', duration: 45, order: 45 },
		{ slug: '04b-prompt-build-website', type: 'guide', duration: 40, order: 50 },
		{ slug: '05-prompt-engineering-lanjutan', type: 'theory', duration: 60, order: 60 },
		{ slug: '05-latihan-prompt-lanjutan', type: 'exercise', duration: 50, order: 65 },
		{ slug: '06-ai-agents', type: 'theory', duration: 45, order: 70 },
		{ slug: '06-latihan-agents', type: 'exercise', duration: 45, order: 75 },
		{ slug: '07-use-case-seharihari', type: 'theory', duration: 25, order: 80 },
		{ slug: '07-latihan-seharihari', type: 'exercise', duration: 30, order: 85 },
		{ slug: '08-use-case-smk', type: 'theory', duration: 30, order: 90 },
		{ slug: '08-latihan-smk', type: 'exercise', duration: 35, order: 95 },
		{ slug: '09-use-case-kuliah', type: 'theory', duration: 30, order: 100 },
		{ slug: '09-latihan-kuliah', type: 'exercise', duration: 35, order: 105 },
		{ slug: '10-use-case-kerja', type: 'theory', duration: 30, order: 110 },
		{ slug: '10-latihan-kerja', type: 'exercise', duration: 40, order: 115 },
		{ slug: '11-ai-untuk-coding-dasar', type: 'theory', duration: 45, order: 120 },
		{ slug: '11-latihan-coding-dasar', type: 'exercise', duration: 50, order: 125 },
		{ slug: '12-ai-untuk-coding-lanjutan', type: 'theory', duration: 60, order: 130 },
		{ slug: '12-latihan-coding-lanjutan', type: 'exercise', duration: 60, order: 135 },
		{ slug: '13-ai-untuk-presentasi', type: 'theory', duration: 25, order: 140 },
		{ slug: '13-latihan-presentasi', type: 'exercise', duration: 30, order: 145 },
		{ slug: '14-ai-untuk-desain-grafis', type: 'theory', duration: 30, order: 150 },
		{ slug: '14-latihan-desain', type: 'exercise', duration: 40, order: 155 },
		{ slug: '14b-prompt-generate-image', type: 'guide', duration: 40, order: 160 },
		{ slug: '15-ai-untuk-data-science', type: 'theory', duration: 45, order: 170 },
		{ slug: '15-latihan-data-science', type: 'exercise', duration: 45, order: 175 },
		{ slug: '16-ai-untuk-bahasa-asing', type: 'theory', duration: 25, order: 180 },
		{ slug: '16-latihan-bahasa', type: 'exercise', duration: 30, order: 185 },
		{ slug: '17-ai-untuk-osint-research', type: 'theory', duration: 35, order: 190 },
		{ slug: '17-latihan-research', type: 'exercise', duration: 35, order: 195 },
		{ slug: '18-ai-untuk-video-musik', type: 'theory', duration: 30, order: 200 },
		{ slug: '18-latihan-video-musik', type: 'exercise', duration: 35, order: 205 },
		{ slug: '19-ai-ethics-safety', type: 'theory', duration: 30, order: 210 },
		{ slug: '19-latihan-ethics', type: 'exercise', duration: 35, order: 215 },
		{ slug: '20-final-project', type: 'capstone', duration: 120, order: 220 }
	];

	for (let i = 0; i < orderedModules.length; i++) {
		const mod = orderedModules[i];
		if (existingSlugs.has(mod.slug)) {
			console.log(`[SKIP ${i + 1}/${orderedModules.length}] ${mod.slug} already in D1.`);
			continue;
		}

		const filePath = join(AI_DIR, `${mod.slug}.md`);
		if (!existsSync(filePath)) {
			console.warn(`File not found: ${filePath}`);
			continue;
		}

		const raw = readFileSync(filePath, 'utf-8');
		const clean = stripFrontmatter(raw);
		const title = extractTitle(raw, mod.slug);

		const blockId = `cb-ai-${mod.slug}`;
		const lessonId = `lesson-ai-${mod.slug}`;

		const blockSql = `
PRAGMA foreign_keys = OFF;

INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  ${escapeSql(blockId)},
  'text',
  ${escapeSql(title)},
  ${escapeSql(clean)},
  NULL,
  '${JSON.stringify({ slug: mod.slug, type: mod.type })}',
  ${mod.order},
  'published',
  datetime('now'),
  datetime('now'),
  ${escapeSql(offeringId)},
  ${escapeSql(courseId)},
  NULL,
  ${escapeSql(mod.slug)},
  NULL,
  ${mod.duration},
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  ${escapeSql(lessonId)},
  ${escapeSql(offeringId)},
  ${escapeSql(blockId)},
  ${escapeSql(title)},
  ${escapeSql(mod.slug)},
  ${mod.order},
  ${mod.duration},
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);
`;

		const chunkFile = join(LMS_DIR, `.tmp_mod_${i}.sql`);
		writeFileSync(chunkFile, blockSql, 'utf-8');

		console.log(`[EXECUTING ${i + 1}/${orderedModules.length}] ${mod.slug}...`);
		try {
			execSync(`CLOUDFLARE_ACCOUNT_ID=${CLOUDFLARE_ACCOUNT_ID} npx wrangler d1 execute ${DB_NAME} --remote --file=${chunkFile}`, {
				cwd: LMS_DIR,
				stdio: 'inherit',
				timeout: 180000
			});
			existingSlugs.add(mod.slug);
		} finally {
			try { execSync(`rm -f ${chunkFile}`); } catch {}
		}
	}

	console.log('✅ Successfully seeded ALL remaining AI Complete Course modules into D1!');
}

main().catch(err => {
	console.error('Migration failed:', err);
	process.exit(1);
});
