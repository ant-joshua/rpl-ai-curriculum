<script lang="ts">
	interface Props {
		diagramString: string;
		category?: string;
		techs?: string[];
	}

	let { diagramString, category = 'software', techs = [] }: Props = $props();

	// Parse nodes from diagram string (e.g. "Client -> Edge -> Worker -> D1")
	interface ArchNode {
		id: number;
		raw: string;
		title: string;
		subtext?: string;
		icon: string;
		type: 'client' | 'edge' | 'compute' | 'storage' | 'ai' | 'security' | 'pipeline';
	}

	function detectNodeType(str: string): { type: ArchNode['type']; icon: string } {
		const s = str.toLowerCase();
		if (s.includes('user') || s.includes('client') || s.includes('browser') || s.includes('untrusted')) {
			return { type: 'client', icon: '👤' };
		}
		if (s.includes('edge') || s.includes('cloudfront') || s.includes('anycast') || s.includes('cdn')) {
			return { type: 'edge', icon: '🌐' };
		}
		if (s.includes('waf') || s.includes('oac') || s.includes('auth') || s.includes('sanitizer') || s.includes('safe')) {
			return { type: 'security', icon: '🛡️' };
		}
		if (s.includes('s3') || s.includes('d1') || s.includes('db') || s.includes('sql') || s.includes('parquet') || s.includes('vector') || s.includes('persistence') || s.includes('tsdb')) {
			return { type: 'storage', icon: '🗄️' };
		}
		if (s.includes('llm') || s.includes('agent') || s.includes('embedding') || s.includes('chunker') || s.includes('critic') || s.includes('planner')) {
			return { type: 'ai', icon: '🤖' };
		}
		if (s.includes('git') || s.includes('runner') || s.includes('scraper') || s.includes('docker') || s.includes('ghcr') || s.includes('deploy')) {
			return { type: 'pipeline', icon: '⚙️' };
		}
		return { type: 'compute', icon: '⚡' };
	}

	let nodes = $derived.by<ArchNode[]>(() => {
		if (!diagramString) return [];
		const parts = diagramString.split('->').map((p) => p.trim()).filter(Boolean);
		return parts.map((part, idx) => {
			let title = part;
			let subtext = '';

			const parenMatch = part.match(/\((.*?)\)/);
			if (parenMatch) {
				title = part.replace(/\(.*?\)/, '').trim();
				subtext = parenMatch[1];
			} else if (part.includes('—')) {
				const split = part.split('—');
				title = split[0].trim();
				subtext = split.slice(1).join('—').trim();
			}

			const meta = detectNodeType(part);

			return {
				id: idx + 1,
				raw: part,
				title,
				subtext,
				icon: meta.icon,
				type: meta.type,
			};
		});
	});

	let selectedNodeId = $state<number>(1);
	let activeView = $state<'visual' | 'ascii'>('visual');

	let selectedNode = $derived(nodes.find((n) => n.id === selectedNodeId) || nodes[0]);

	function getNodeSpec(node: ArchNode | undefined) {
		if (!node) return null;
		switch (node.type) {
			case 'client':
				return {
					boundary: 'Public / Untrusted Zone',
					protocol: 'HTTPS / TLS 1.3',
					latency: '< 50ms Network Boundary',
					description: 'Inisiasi request dari user client browser atau automated payload webhook.',
				};
			case 'edge':
				return {
					boundary: 'Edge Anycast Network (Global POPs)',
					protocol: 'HTTP/2, HTTP/3, WebSockets',
					latency: '< 15ms TTFB Caching Layer',
					description: 'Terminasi SSL/TLS di edge, proteksi DDoS, dan routing traffic berkecepatan tinggi.',
				};
			case 'security':
				return {
					boundary: 'Security & Identity Filter',
					protocol: 'HMAC / JWT / IAM Signature',
					latency: '< 5ms Policy Validation',
					description: 'Validasi token otentikasi, sanitasi input, mitigasi injeksi, dan audit otorisasi.',
				};
			case 'compute':
				return {
					boundary: 'Stateless Application Execution',
					protocol: 'Internal Microservice / RPC',
					latency: 'V8 Isolate / Sub-millisecond Cold Start',
					description: 'Eksekusi business logic, pemrosesan event, dan koordinasi downstream service.',
				};
			case 'storage':
				return {
					boundary: 'Data Persistence & State Store',
					protocol: 'SQLite D1 / S3 Blob / Indexed Vector',
					latency: 'ACID Consistent / Encrypted at Rest',
					description: 'Penyimpanan terenkripsi dengan jaminan konsistensi data dan kontrol akses ketat.',
				};
			case 'ai':
				return {
					boundary: 'AI Inference & Orchestration Pipeline',
					protocol: 'OpenAI-compatible JSON Streaming',
					latency: 'Batched / Parallel Evaluation',
					description: 'RAG context injection, embedding cosinus similarity, atau agentic reasoning tool calling.',
				};
			case 'pipeline':
				return {
					boundary: 'CI/CD Automated Execution Runner',
					protocol: 'Container OCI / Ephemeral Agent',
					latency: 'Deterministically Verified Runs',
					description: 'Pipeline build, packaging container image, automated testing, dan deployment hook.',
				};
		}
	}

	let activeSpec = $derived(getNodeSpec(selectedNode));
</script>

<div class="arch-visualizer-container">
	<!-- Tab Bar -->
	<div class="visualizer-header">
		<div class="header-left">
			<span class="arch-label">📐 SYSTEM ARCHITECTURE BLUEPRINT</span>
			<span class="nodes-count-tag">{nodes.length} Connected Stages</span>
		</div>
		<div class="header-tabs">
			<button
				type="button"
				class="tab-btn"
				class:active={activeView === 'visual'}
				onclick={() => (activeView = 'visual')}
			>
				📊 Visual Flow
			</button>
			<button
				type="button"
				class="tab-btn"
				class:active={activeView === 'ascii'}
				onclick={() => (activeView = 'ascii')}
			>
				📝 Raw ASCII
			</button>
		</div>
	</div>

	<!-- Visual Mode -->
	{#if activeView === 'visual'}
		<div class="flow-stage-viewport">
			<div class="flow-track">
				{#each nodes as node, idx}
					<div
						class="node-card"
						class:selected={selectedNodeId === node.id}
						class:type-client={node.type === 'client'}
						class:type-edge={node.type === 'edge'}
						class:type-compute={node.type === 'compute'}
						class:type-storage={node.type === 'storage'}
						class:type-security={node.type === 'security'}
						class:type-ai={node.type === 'ai'}
						class:type-pipeline={node.type === 'pipeline'}
						onclick={() => (selectedNodeId = node.id)}
						role="button"
						tabindex="0"
						onkeydown={(e) => e.key === 'Enter' && (selectedNodeId = node.id)}
					>
						<div class="node-top">
							<span class="node-seq">0{node.id}</span>
							<span class="node-icon">{node.icon}</span>
						</div>
						<div class="node-title">{node.title}</div>
						{#if node.subtext}
							<div class="node-sub">{node.subtext}</div>
						{/if}
						<div class="node-type-badge">{node.type.toUpperCase()}</div>
					</div>

					{#if idx < nodes.length - 1}
						<div class="flow-connector">
							<div class="flow-line">
								<span class="flow-dot"></span>
							</div>
							<span class="flow-arrow">▶</span>
						</div>
					{/if}
				{/each}
			</div>
		</div>

		<!-- Interactive Node Inspector Box -->
		{#if selectedNode && activeSpec}
			<div class="node-inspector">
				<div class="inspector-header">
					<div class="inspector-title">
						<span class="insp-icon">{selectedNode.icon}</span>
						<span class="insp-name">Stage 0{selectedNode.id}: {selectedNode.title}</span>
						{#if selectedNode.subtext}
							<span class="insp-sub">({selectedNode.subtext})</span>
						{/if}
					</div>
					<span class="insp-badge">{selectedNode.type.toUpperCase()}</span>
				</div>

				<p class="insp-desc">{activeSpec.description}</p>

				<div class="inspector-grid">
					<div class="spec-item">
						<span class="spec-label">Security Boundary:</span>
						<span class="spec-value">{activeSpec.boundary}</span>
					</div>
					<div class="spec-item">
						<span class="spec-label">Protocol / Spec:</span>
						<span class="spec-value font-mono">{activeSpec.protocol}</span>
					</div>
					<div class="spec-item">
						<span class="spec-label">Latency Profile:</span>
						<span class="spec-value">{activeSpec.latency}</span>
					</div>
				</div>
			</div>
		{/if}
	{:else}
		<!-- Raw ASCII View -->
		<div class="ascii-viewport">
			<pre class="ascii-pre">{diagramString}</pre>
		</div>
	{/if}
</div>

<style>
	.arch-visualizer-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		overflow: hidden;
		margin: 1rem 0 1.25rem;
		font-family: 'Inter', system-ui, sans-serif;
	}

	.visualizer-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		padding: 0.65rem 1rem;
		gap: 1rem;
		flex-wrap: wrap;
	}

	.header-left {
		display: flex;
		align-items: center;
		gap: 8px;
	}

	.arch-label {
		font-size: 0.75rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.6px;
	}

	.nodes-count-tag {
		font-size: 0.7rem;
		font-weight: 600;
		background: #ffffff;
		border: 1px solid #ded8cc;
		color: #4a5568;
		padding: 1px 6px;
		border-radius: 4px;
	}

	.header-tabs {
		display: flex;
		gap: 4px;
	}

	.tab-btn {
		font-size: 0.76rem;
		font-weight: 600;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.25rem 0.65rem;
		border-radius: 4px;
		cursor: pointer;
		color: #4a5568;
		transition: all 0.15s ease;
	}

	.tab-btn:hover {
		border-color: #1e3a5f;
		color: #1e3a5f;
	}

	.tab-btn.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	/* Flow Stage Viewport */
	.flow-stage-viewport {
		padding: 1.25rem 1rem;
		overflow-x: auto;
		background: #fcfbf9;
	}

	.flow-track {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		min-width: 100%;
	}

	.node-card {
		background: #ffffff;
		border: 2px solid #ded8cc;
		border-radius: 8px;
		padding: 0.85rem 1rem;
		min-width: 170px;
		max-width: 210px;
		cursor: pointer;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		transition: all 0.15s ease;
		user-select: none;
	}

	.node-card:hover {
		border-color: #1e3a5f;
		transform: translateY(-2px);
		box-shadow: 0 4px 10px rgba(0, 0, 0, 0.05);
	}

	.node-card.selected {
		border-color: #1e3a5f;
		background: #f0f7ff;
		box-shadow: 0 0 0 1px #1e3a5f;
	}

	.node-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.node-seq {
		font-size: 0.7rem;
		font-family: monospace;
		font-weight: 700;
		color: #a0aec0;
	}

	.node-icon {
		font-size: 1.15rem;
	}

	.node-title {
		font-size: 0.86rem;
		font-weight: 700;
		color: #1e3a5f;
		line-height: 1.25;
	}

	.node-sub {
		font-size: 0.72rem;
		color: #718096;
		line-height: 1.25;
	}

	.node-type-badge {
		align-self: flex-start;
		font-size: 0.65rem;
		font-weight: 800;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		color: #4a5568;
		padding: 1px 5px;
		border-radius: 3px;
		letter-spacing: 0.4px;
		margin-top: 2px;
	}

	/* Connector */
	.flow-connector {
		display: flex;
		align-items: center;
		color: #a0aec0;
		padding: 0 0.15rem;
		flex-shrink: 0;
	}

	.flow-line {
		width: 24px;
		height: 2px;
		background: #cbd5e0;
		position: relative;
	}

	.flow-arrow {
		font-size: 0.65rem;
		color: #718096;
		margin-left: -2px;
	}

	/* Inspector Box */
	.node-inspector {
		border-top: 1px solid #ded8cc;
		background: #ffffff;
		padding: 1rem 1.25rem;
	}

	.inspector-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.45rem;
	}

	.inspector-title {
		display: flex;
		align-items: center;
		gap: 6px;
	}

	.insp-icon {
		font-size: 1rem;
	}

	.insp-name {
		font-size: 0.9rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.insp-sub {
		font-size: 0.78rem;
		color: #718096;
	}

	.insp-badge {
		font-size: 0.68rem;
		font-weight: 800;
		background: #edf7f0;
		color: #2d7a4f;
		border: 1px solid #b8e2c8;
		padding: 2px 7px;
		border-radius: 4px;
	}

	.insp-desc {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 0.85rem;
	}

	.inspector-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
		gap: 0.75rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
	}

	.spec-item {
		display: flex;
		flex-direction: column;
		gap: 2px;
	}

	.spec-label {
		font-size: 0.7rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
		letter-spacing: 0.4px;
	}

	.spec-value {
		font-size: 0.78rem;
		color: #1e3a5f;
		font-weight: 600;
	}

	.font-mono {
		font-family: monospace;
	}

	/* ASCII Pre */
	.ascii-viewport {
		padding: 1rem;
		background: #1e293b;
	}

	.ascii-pre {
		margin: 0;
		color: #38bdf8;
		font-family: 'SFMono-Regular', Consolas, monospace;
		font-size: 0.82rem;
		line-height: 1.5;
		overflow-x: auto;
		white-space: pre-wrap;
	}
</style>
