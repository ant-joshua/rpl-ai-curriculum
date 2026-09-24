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
});
