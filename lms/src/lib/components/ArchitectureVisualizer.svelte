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
	let activeView = $state<'visual' | 'simulate' | 'ascii'>('visual');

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

	// ─── Paperdraw-style Chaos & Traffic Simulator Engine ───
	let isSimulating = $state(true);
	let baseRps = $state(1500);
	let chaosDbKill = $state(false);
	let chaosLatencySpike = $state(false);
	let chaosDdos = $state(false);

	let effectiveRps = $derived(chaosDdos ? baseRps * 5 : baseRps);

	let metrics = $derived.by(() => {
		if (!isSimulating) {
			return {
				status: 'PAUSED',
				statusClass: 'status-paused',
				successRate: 100,
				p99Latency: 0,
				errRate: 0,
				takeaway: 'Simulator dijeda. Tekan tombol Play untuk memulai simulasi trafik.',
			};
		}

		if (chaosDbKill) {
			return {
				status: 'OUTAGE (500 CRITICAL)',
				statusClass: 'status-outage',
				successRate: 24.5,
				p99Latency: chaosLatencySpike ? 1420 : 640,
				errRate: 75.5,
				takeaway: 'CRITICAL FAILURE: Storage/DB layer down! Tanpa circuit breaker atau stale-cache fallback, seluruh request downstream meledak menjadi HTTP 500 error.',
			};
		}

		if (chaosDdos && chaosLatencySpike) {
			return {
				status: 'DEGRADED (OVERLOAD + SPIKE)',
				statusClass: 'status-degraded',
				successRate: 72.0,
				p99Latency: 920,
				errRate: 28.0,
				takeaway: 'PERINGATAN: Trafik melonjak 5x lipat bersamaan latensi upstream. Buffer queue mulai penuh, rate limiter membatasi 28% request (HTTP 429).',
			};
		}

		if (chaosDdos) {
			return {
				status: 'DEGRADED (BURST TRAFFIC)',
				statusClass: 'status-degraded',
				successRate: 88.5,
				p99Latency: 180,
				errRate: 11.5,
				takeaway: 'HIGH LOAD: Volume trafik 5x base rate. Edge CDN menyerap 75% traffic statis, compute layer menangani sisa dynamic request.',
			};
		}

		if (chaosLatencySpike) {
			return {
				status: 'DEGRADED (LATENCY SPIKE)',
				statusClass: 'status-degraded',
				successRate: 97.2,
				p99Latency: 820,
				errRate: 2.8,
				takeaway: 'LATENCY ALERT: Delay jaringan +800ms terdeteksi. Waktu respon p99 melambat drastis mendekati batas gateway timeout.',
			};
		}

		return {
			status: 'HEALTHY (200 OK)',
			statusClass: 'status-healthy',
			successRate: 99.98,
			p99Latency: 14,
			errRate: 0.02,
			takeaway: 'SISTEM STABIL: Aliran paket mengalir lancar melalui setiap boundary tanpa bottleneck atau packet drop.',
		};
	});

	function getNodeSimHealth(node: ArchNode) {
		if (!isSimulating) return { badge: 'IDLE', color: '#718096' };
		if (node.type === 'storage' && chaosDbKill) {
			return { badge: '💥 DOWN', color: '#a63d40' };
		}
		if (chaosLatencySpike) {
			return { badge: '🐢 +800ms', color: '#b8860b' };
		}
		if (chaosDdos) {
			return { badge: '🔥 5x LOAD', color: '#d97706' };
		}
		return { badge: '✓ OPTIMAL', color: '#2d7a4f' };
	}

	function resetChaos() {
		chaosDbKill = false;
		chaosLatencySpike = false;
		chaosDdos = false;
		baseRps = 1500;
	}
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
				class="tab-btn sim-tab-btn"
				class:active={activeView === 'simulate'}
				onclick={() => (activeView = 'simulate')}
			>
				⚡ Traffic Simulator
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
					<span class="insp-type-pill">{selectedNode.type.toUpperCase()} SPEC</span>
				</div>

				<p class="insp-desc">{activeSpec.description}</p>

				<div class="inspector-grid">
					<div class="spec-item">
						<span class="spec-label">Security Boundary</span>
						<span class="spec-value">{activeSpec.boundary}</span>
					</div>
					<div class="spec-item">
						<span class="spec-label">Protocol & Wire</span>
						<span class="spec-value font-mono">{activeSpec.protocol}</span>
					</div>
					<div class="spec-item">
						<span class="spec-label">Latency Expectation</span>
						<span class="spec-value">{activeSpec.latency}</span>
					</div>
				</div>
			</div>
		{/if}
	{:else if activeView === 'simulate'}
		<!-- Paperdraw-style System Design & Chaos Simulator -->
		<div class="simulator-canvas">
			<!-- Telemetry Dashboard Bar -->
			<div class="sim-dashboard-bar">
				<div class="metric-item">
					<span class="metric-label">STATUS SISTEM</span>
					<span class="metric-value status-badge {metrics.statusClass}">
						{metrics.status}
					</span>
				</div>
				<div class="metric-item">
					<span class="metric-label">THROUGHPUT</span>
					<span class="metric-value font-mono">{effectiveRps.toLocaleString()} req/s</span>
				</div>
				<div class="metric-item">
					<span class="metric-label">SUCCESS RATE</span>
					<span class="metric-value font-mono" class:text-danger={metrics.successRate < 90}>
						{metrics.successRate.toFixed(1)}%
					</span>
				</div>
				<div class="metric-item">
					<span class="metric-label">P99 LATENCY</span>
					<span class="metric-value font-mono" class:text-warning={metrics.p99Latency > 200}>
						{metrics.p99Latency} ms
					</span>
				</div>
				<div class="metric-actions">
					<button
						type="button"
						class="btn-sim-toggle"
						onclick={() => (isSimulating = !isSimulating)}
					>
						{isSimulating ? '⏸ Pause' : '▶ Resume'}
					</button>
					<button
						type="button"
						class="btn-sim-reset"
						onclick={resetChaos}
						title="Reset chaos to healthy state"
					>
						🧹 Reset
					</button>
				</div>
			</div>

			<!-- Live Particle Track Canvas -->
			<div class="sim-track-viewport">
				<div class="sim-track">
					{#each nodes as node, idx}
						{@const health = getNodeSimHealth(node)}
						<div
							class="sim-node-box"
							class:sim-node-failed={health.badge.includes('DOWN')}
							class:sim-node-warn={health.badge.includes('800ms') || health.badge.includes('LOAD')}
						>
							<div class="sim-node-head">
								<span class="sim-node-icon">{node.icon}</span>
								<span class="sim-health-pill" style="border-color: {health.color}; color: {health.color}">
									{health.badge}
								</span>
							</div>
							<div class="sim-node-name">{node.title}</div>
							<div class="sim-node-type">{node.type}</div>
						</div>

						{#if idx < nodes.length - 1}
							<div class="sim-flow-channel">
								<div class="sim-wire" class:sim-wire-active={isSimulating}>
									{#if isSimulating}
										<span class="sim-packet packet-1" class:packet-error={chaosDbKill}></span>
										<span class="sim-packet packet-2" class:packet-error={chaosDbKill}></span>
									{/if}
								</div>
								<span class="sim-arrow">➔</span>
							</div>
						{/if}
					{/each}
				</div>
			</div>

			<!-- Chaos Engineering Control Panel -->
			<div class="chaos-controls-panel">
				<div class="chaos-title-row">
					<div class="chaos-title">
						<span>⚡ Chaos Injection & Stress Testing (Paperdraw Engine)</span>
					</div>
					<div class="rps-slider-wrap">
						<span class="slider-label">Trafik Dasar: <strong>{baseRps} RPS</strong></span>
						<input
							type="range"
							min="100"
							max="10000"
							step="200"
							bind:value={baseRps}
							class="sim-slider"
						/>
					</div>
				</div>

				<div class="chaos-buttons-grid">
					<button
						type="button"
						class="btn-chaos"
						class:active={chaosDbKill}
						onclick={() => (chaosDbKill = !chaosDbKill)}
					>
						<span class="chaos-icon">💥</span>
						<div class="chaos-btn-text">
							<strong>Kill Storage/DB Layer</strong>
							<small>{chaosDbKill ? 'Nonaktifkan (Pulihkan)' : 'Simulasi Kegagalan Basis Data'}</small>
						</div>
					</button>

					<button
						type="button"
						class="btn-chaos"
						class:active={chaosLatencySpike}
						onclick={() => (chaosLatencySpike = !chaosLatencySpike)}
					>
						<span class="chaos-icon">🐢</span>
						<div class="chaos-btn-text">
							<strong>Inject +800ms Latency</strong>
							<small>{chaosLatencySpike ? 'Nonaktifkan Latensi' : 'Spike Jaringan Upstream'}</small>
						</div>
					</button>

					<button
						type="button"
						class="btn-chaos"
						class:active={chaosDdos}
						onclick={() => (chaosDdos = !chaosDdos)}
					>
						<span class="chaos-icon">💣</span>
						<div class="chaos-btn-text">
							<strong>Simulate DDoS Flood (5x)</strong>
							<small>{chaosDdos ? 'Turunkan Trafik' : 'Ledakan Beban Ekstrem'}</small>
						</div>
					</button>
				</div>

				<!-- Educational Takeaway Card -->
				<div class="chaos-takeaway-box" class:takeaway-danger={chaosDbKill} class:takeaway-warn={chaosLatencySpike || chaosDdos}>
					<span class="takeaway-badge">💡 SYSTEM DESIGN LESSON</span>
					<p class="takeaway-text">{metrics.takeaway}</p>
				</div>
			</div>
		</div>
	{:else}
		<!-- ASCII Mode -->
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
		margin: 1.25rem 0;
		overflow: hidden;
	}

	.visualizer-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0.65rem 1rem;
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.header-left {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.arch-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.5px;
	}

	.nodes-count-tag {
		font-size: 0.68rem;
		background: #ede8dc;
		color: #555;
		padding: 2px 7px;
		border-radius: 4px;
		font-weight: 600;
	}

	.header-tabs {
		display: flex;
		gap: 4px;
	}

	.tab-btn {
		background: transparent;
		border: 1px solid transparent;
		padding: 4px 10px;
		font-size: 0.75rem;
		font-weight: 600;
		color: #555;
		border-radius: 4px;
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.tab-btn:hover {
		color: #1e3a5f;
		background: #ede8dc;
	}

	.tab-btn.active {
		background: #ffffff;
		border-color: #ded8cc;
		color: #1e3a5f;
	}

	.sim-tab-btn {
		color: #2d7a4f;
	}
	.sim-tab-btn.active {
		border-color: #2d7a4f;
		color: #2d7a4f;
		font-weight: 700;
	}

	/* Flow Viewport */
	.flow-stage-viewport {
		padding: 1.25rem 1rem;
		overflow-x: auto;
		background: #ffffff;
	}

	.flow-track {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		min-width: max-content;
		padding: 0.5rem 0.25rem;
	}

	/* Node Cards */
	.node-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		min-width: 140px;
		max-width: 180px;
		cursor: pointer;
		transition: all 0.15s ease;
		display: flex;
		flex-direction: column;
		gap: 4px;
		position: relative;
	}

	.node-card:hover {
		border-color: #1e3a5f;
		background: #faf8f5;
	}

	.node-card.selected {
		border-color: #1e3a5f;
		border-width: 2px;
		padding: calc(0.75rem - 1px);
		background: #f4f8fb;
	}

	.node-top {
		display: flex;
		align-items: center;
		justify-content: space-between;
	}

	.node-seq {
		font-size: 0.65rem;
		font-weight: 700;
		color: #888;
		font-family: monospace;
	}

	.node-icon {
		font-size: 1.1rem;
	}

	.node-title {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
		line-height: 1.25;
		word-break: break-word;
	}

	.node-sub {
		font-size: 0.68rem;
		color: #666;
		line-height: 1.2;
		word-break: break-word;
	}

	.node-type-badge {
		font-size: 0.62rem;
		font-weight: 700;
		color: #555;
		background: #f0ece3;
		padding: 2px 5px;
		border-radius: 3px;
		margin-top: 4px;
		width: fit-content;
	}

	/* Node Type Highlights */
	.type-client .node-type-badge { background: #e0f2fe; color: #0369a1; }
	.type-edge .node-type-badge { background: #fef3c7; color: #b45309; }
	.type-compute .node-type-badge { background: #dbeafe; color: #1d4ed8; }
	.type-storage .node-type-badge { background: #dcfce7; color: #15803d; }
	.type-security .node-type-badge { background: #fce7f3; color: #be185d; }
	.type-ai .node-type-badge { background: #ede9fe; color: #6d28d9; }
	.type-pipeline .node-type-badge { background: #ffedd5; color: #c2410c; }

	/* Connector */
	.flow-connector {
		display: flex;
		align-items: center;
		gap: 2px;
		padding: 0 4px;
	}

	.flow-line {
		width: 24px;
		height: 2px;
		background: #ded8cc;
		position: relative;
	}

	.flow-arrow {
		font-size: 0.65rem;
		color: #ded8cc;
	}

	/* Node Inspector */
	.node-inspector {
		padding: 1rem;
		background: #ffffff;
		border-top: 1px solid #ded8cc;
	}

	.inspector-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
		margin-bottom: 0.65rem;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.inspector-title {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.insp-icon { font-size: 1.15rem; }
	.insp-name { font-size: 0.92rem; font-weight: 700; color: #1e3a5f; }
	.insp-sub { font-size: 0.8rem; color: #666; }

	.insp-type-pill {
		font-size: 0.65rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #f0ece3;
		border: 1px solid #ded8cc;
		padding: 2px 8px;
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

	/* ─── Simulator Styles ─── */
	.simulator-canvas {
		background: #ffffff;
	}

	.sim-dashboard-bar {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0.75rem 1rem;
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		flex-wrap: wrap;
		gap: 1rem;
	}

	.metric-item {
		display: flex;
		flex-direction: column;
		gap: 2px;
	}

	.metric-label {
		font-size: 0.65rem;
		font-weight: 700;
		color: #718096;
		letter-spacing: 0.5px;
	}

	.metric-value {
		font-size: 0.9rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.status-badge {
		padding: 2px 8px;
		border-radius: 4px;
		font-size: 0.75rem;
	}
	.status-healthy { background: #dcfce7; color: #166534; border: 1px solid #86efac; }
	.status-degraded { background: #fef3c7; color: #92400e; border: 1px solid #fde68a; }
	.status-outage { background: #fee2e2; color: #991b1b; border: 1px solid #fca5a5; }
	.status-paused { background: #f1f5f9; color: #475569; border: 1px solid #cbd5e1; }

	.text-danger { color: #dc2626 !important; }
	.text-warning { color: #d97706 !important; }

	.metric-actions {
		display: flex;
		gap: 6px;
	}

	.btn-sim-toggle, .btn-sim-reset {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 4px 10px;
		border-radius: 4px;
		font-size: 0.75rem;
		font-weight: 600;
		cursor: pointer;
		color: #1e3a5f;
	}

	.btn-sim-toggle:hover, .btn-sim-reset:hover {
		background: #ede8dc;
	}

	/* Sim Track Viewport */
	.sim-track-viewport {
		padding: 1.5rem 1rem;
		overflow-x: auto;
		background: #fafaf9;
		border-bottom: 1px solid #ded8cc;
	}

	.sim-track {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		min-width: max-content;
		padding: 0.5rem 0;
	}

	.sim-node-box {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		min-width: 140px;
		max-width: 170px;
		display: flex;
		flex-direction: column;
		gap: 4px;
	}

	.sim-node-failed {
		border-color: #dc2626;
		background: #fef2f2;
	}

	.sim-node-warn {
		border-color: #d97706;
		background: #fffbeb;
	}

	.sim-node-head {
		display: flex;
		align-items: center;
		justify-content: space-between;
	}

	.sim-node-icon { font-size: 1.1rem; }

	.sim-health-pill {
		font-size: 0.65rem;
		font-weight: 700;
		border: 1px solid;
		padding: 1px 5px;
		border-radius: 3px;
	}

	.sim-node-name {
		font-size: 0.8rem;
		font-weight: 700;
		color: #1e3a5f;
		line-height: 1.25;
	}

	.sim-node-type {
		font-size: 0.65rem;
		color: #718096;
		text-transform: uppercase;
	}

	/* Sim Flow Wire & Moving Packets */
	.sim-flow-channel {
		display: flex;
		align-items: center;
		gap: 2px;
		padding: 0 4px;
	}

	.sim-wire {
		width: 36px;
		height: 4px;
		background: #e2e8f0;
		border-radius: 2px;
		position: relative;
		overflow: hidden;
	}

	.sim-wire-active {
		background: #cbd5e1;
	}

	.sim-packet {
		position: absolute;
		top: 0;
		bottom: 0;
		width: 10px;
		background: #2d7a4f;
		border-radius: 2px;
		animation: packetMove 1.2s infinite linear;
	}

	.packet-1 { left: -10px; }
	.packet-2 { left: -10px; animation-delay: 0.6s; }

	.packet-error {
		background: #dc2626 !important;
	}

	@keyframes packetMove {
		0% { left: -10px; opacity: 0; }
		20% { opacity: 1; }
		80% { opacity: 1; }
		100% { left: 36px; opacity: 0; }
	}

	.sim-arrow {
		font-size: 0.75rem;
		color: #94a3b8;
	}

	/* Chaos Controls Panel */
	.chaos-controls-panel {
		padding: 1rem;
		background: #ffffff;
	}

	.chaos-title-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		margin-bottom: 0.75rem;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.chaos-title {
		font-size: 0.8rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.rps-slider-wrap {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.slider-label {
		font-size: 0.75rem;
		color: #555;
	}

	.sim-slider {
		cursor: pointer;
		accent-color: #1e3a5f;
	}

	.chaos-buttons-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
		gap: 0.75rem;
		margin-bottom: 0.75rem;
	}

	.btn-chaos {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.75rem;
		display: flex;
		align-items: center;
		gap: 0.65rem;
		cursor: pointer;
		text-align: left;
		transition: all 0.15s ease;
	}

	.btn-chaos:hover {
		background: #f0ece3;
		border-color: #1e3a5f;
	}

	.btn-chaos.active {
		background: #fee2e2;
		border-color: #dc2626;
	}

	.chaos-icon { font-size: 1.3rem; }

	.chaos-btn-text {
		display: flex;
		flex-direction: column;
		gap: 1px;
	}

	.chaos-btn-text strong {
		font-size: 0.78rem;
		color: #1e3a5f;
	}

	.btn-chaos.active .chaos-btn-text strong {
		color: #991b1b;
	}

	.chaos-btn-text small {
		font-size: 0.68rem;
		color: #666;
	}

	/* Takeaway Box */
	.chaos-takeaway-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 0.85rem;
	}

	.takeaway-badge {
		font-size: 0.65rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.4px;
		display: block;
		margin-bottom: 2px;
	}

	.takeaway-text {
		font-size: 0.8rem;
		color: #334155;
		line-height: 1.45;
		margin: 0;
	}

	.takeaway-danger {
		background: #fef2f2;
		border-color: #fca5a5;
	}
	.takeaway-danger .takeaway-badge { color: #991b1b; }
	.takeaway-danger .takeaway-text { color: #991b1b; }

	.takeaway-warn {
		background: #fffbeb;
		border-color: #fde68a;
	}
	.takeaway-warn .takeaway-badge { color: #92400e; }
	.takeaway-warn .takeaway-text { color: #92400e; }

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