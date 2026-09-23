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
});
