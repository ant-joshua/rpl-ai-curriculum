import { jsonResponse } from '$lib/server/d1';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

interface ArchitectureNode {
	id: string;
	label: string;
	type: 'gateway' | 'compute' | 'database' | 'queue' | 'storage' | 'security' | 'ai';
	provider: string;
	x: number;
	y: number;
	width: number;
	height: number;
	specs?: {
		cpu?: string;
		ram?: string;
		engine?: string;
		ttl?: string;
		notes?: string;
	};
}

interface ArchitectureEdge {
	id: string;
	from: string;
	to: string;
	protocol: string;
	latencyMs: number;
}

export async function POST({ request }: { request: Request }): Promise<Response> {
	try {
		const body = (await request.json().catch(() => ({}))) as {
			prompt?: string;
			targetStack?: string;
		};

		const prompt = (body.prompt || '').trim();
		const targetStack = body.targetStack || 'universal';

		if (!prompt) {
			return jsonResponse({ success: false, error: 'Prompt arsitektur wajib diisi.' }, 400);
		}

		const systemPrompt = `You are a Principal Cloud & Distributed Systems Architect.
Your task is to design a high-performance, resilient production architecture based on the user's prompt.
Target ecosystem: ${targetStack}.

Generate a complete, valid JSON structure:
{
  "title": "Short architecture system name",
  "summary": "1-2 sentences explaining key architecture choices",
  "nodes": [
    {
      "id": "node-unique-id",
      "label": "Component Name",
      "type": "gateway | compute | database | queue | storage | security | ai",
      "provider": "Cloudflare / AWS / Docker / GCP / Postgres / etc",
      "x": number (tier 1: 80, tier 2: 380, tier 3: 680),
      "y": number (spread vertically: 100, 220, 340, 460),
      "width": 220,
      "height": 84,
      "specs": {
        "cpu": "e.g. 2 vCPU or Serverless",
        "ram": "e.g. 4 GB or 128 MB isolate",
        "engine": "e.g. PostgreSQL 16 / D1 SQLite / Redis 7 / Kafka",
        "ttl": "e.g. 3600s / no-cache",
        "notes": "key resilience feature"
      }
    }
  ],
  "edges": [
    {
      "id": "edge-id",
      "from": "source-node-id",
      "to": "target-node-id",
      "protocol": "e.g. HTTPS / TLS 1.3 / gRPC / TCP 5432 / SQS Batch",
      "latencyMs": 4
    }
  ]
}

RULES:
1. Always layout nodes in logical left-to-right tiers:
   - Tier 1 (x: 80): Gateway / Ingress / CDN / WAF
   - Tier 2 (x: 380): Compute / Services / Microservices / Workers
   - Tier 3 (x: 680): Databases / Caches / Queues / Storage / AI Models
2. Ensure every edge connects existing node IDs from left to right.
3. Return ONLY the strict JSON object. No Markdown wrappers, no introductory or trailing text.`;

		let responseText = '';
		try {
			const aiRes = await fetch(NINE_ROUTER_URL, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
				},
				body: JSON.stringify({
					model: DEFAULT_MODEL,
					messages: [
						{ role: 'system', content: systemPrompt },
						{ role: 'user', content: `Design architecture for: ${prompt}. Prefer modern best practices.` },
					],
					temperature: 0.2,
					max_tokens: 2000,
				}),
			});

			if (aiRes.ok) {
				const aiData = (await aiRes.json()) as any;
				responseText = aiData.choices?.[0]?.message?.content || '';
			}
		} catch (e) {
			console.error('9router architecture generator fetch error:', e);
		}

		let parsed: any = null;
		if (responseText) {
			try {
				let cleaned = responseText.trim();
				if (cleaned.startsWith('```json')) {
					cleaned = cleaned.replace(/^```json\s*/i, '').replace(/\s*```$/, '');
				} else if (cleaned.startsWith('```')) {
					cleaned = cleaned.replace(/^```\s*/i, '').replace(/\s*```$/, '');
				}
				parsed = JSON.parse(cleaned);
			} catch (e) {
				console.warn('Failed to parse AI response JSON, falling back:', e);
			}
		}

		// Fallback topology if AI failed or returned invalid JSON
		if (!parsed || !Array.isArray(parsed.nodes) || parsed.nodes.length === 0) {
			const cleanSlug = prompt.toLowerCase().replace(/[^a-z0-9]+/g, '-').slice(0, 24);
			parsed = {
				title: `Architecture: ${prompt.slice(0, 40)}`,
				summary: `High-availability cloud architecture optimized for low-latency request pipelines.`,
				nodes: [
					{
						id: 'gw-ingress',
						label: 'Edge Gateway & Anycast',
						type: 'gateway',
						provider: 'Cloudflare / AWS ALB',
						x: 80,
						y: 180,
						width: 220,
						height: 84,
						specs: { cpu: 'Global Edge', ram: 'Unmetered', engine: 'TLS 1.3 / HTTP3' },
					},
					{
						id: 'svc-core',
						label: `${prompt.slice(0, 16)} Core Service`,
						type: 'compute',
						provider: 'Docker Container / Worker',
						x: 380,
						y: 120,
						width: 220,
						height: 84,
						specs: { cpu: '2 vCPU', ram: '2 GB', engine: 'Node / Go / Python' },
					},
					{
						id: 'svc-worker',
						label: 'Async Worker Task',
						type: 'compute',
						provider: 'Serverless Background Worker',
						x: 380,
						y: 260,
						width: 220,
						height: 84,
						specs: { cpu: '1 vCPU', ram: '512 MB', engine: 'Task Queue Worker' },
					},
					{
						id: 'db-primary',
						label: 'Primary Storage DB',
						type: 'database',
						provider: 'PostgreSQL / D1',
						x: 680,
						y: 80,
						width: 220,
						height: 84,
						specs: { cpu: '2 vCPU', ram: '4 GB', engine: 'PostgreSQL 16' },
					},
					{
						id: 'cache-redis',
						label: 'In-Memory Cache Layer',
						type: 'database',
						provider: 'Redis / KV Store',
						x: 680,
						y: 200,
						width: 220,
						height: 84,
						specs: { ram: '1 GB', engine: 'Redis 7 / KV', ttl: '600s' },
					},
					{
						id: 'queue-event',
						label: 'Event Broker / Queue',
						type: 'queue',
						provider: 'Kafka / Cloudflare Queues',
						x: 680,
						y: 320,
						width: 220,
						height: 84,
						specs: { engine: 'Kafka / PubSub', notes: 'At-least-once delivery' },
					},
				],
				edges: [
					{ id: 'e-1', from: 'gw-ingress', to: 'svc-core', protocol: 'HTTPS / JSON', latencyMs: 2 },
					{ id: 'e-2', from: 'svc-core', to: 'cache-redis', protocol: 'Redis TCP', latencyMs: 1 },
					{ id: 'e-3', from: 'svc-core', to: 'db-primary', protocol: 'SQL TCP:5432', latencyMs: 5 },
					{ id: 'e-4', from: 'svc-core', to: 'queue-event', protocol: 'AMQP Publish', latencyMs: 3 },
					{ id: 'e-5', from: 'queue-event', to: 'svc-worker', protocol: 'Consumer Poll', latencyMs: 4 },
				],
			};
		}

		return jsonResponse({
			success: true,
			data: parsed,
		});
	} catch (err: any) {
		console.error('Architecture generation endpoint error:', err);
		return jsonResponse({ success: false, error: err?.message || 'Server error' }, 500);
	}
}
