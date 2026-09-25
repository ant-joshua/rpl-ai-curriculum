<script lang="ts">
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface TestCase {
		input: any[];
		expected: any;
		description: string;
	}

	interface Problem {
		slug: string;
		title: string;
		difficulty: 'Easy' | 'Medium' | 'Hard';
		category: string;
		backendUse: string;
		timeTarget: string;
		spaceTarget: string;
		starterCode: string;
		fnName: string;
		solutionCode: string;
		description: string;
		testCases: TestCase[];
	}

	const PROBLEMS: Problem[] = [
		{
			slug: 'two-sum',
			title: 'Two Sum (Hash Map Index Lookup)',
			difficulty: 'Easy',
			category: 'Arrays & Hashing',
			backendUse: 'Foreign-key in-memory batch join lookup pada microservices aggregators.',
			timeTarget: 'O(N)',
			spaceTarget: 'O(N)',
			fnName: 'twoSum',
			starterCode: `function twoSum(nums, target) {
  // Tulis solusi O(N) menggunakan Map/Object
  const seen = new Map();
  for (let i = 0; i < nums.length; i++) {
    const complement = target - nums[i];
    if (seen.has(complement)) {
      return [seen.get(complement), i];
    }
    seen.set(nums[i], i);
  }
  return [];
}`,
			solutionCode: `function twoSum(nums, target) {
  const seen = new Map();
  for (let i = 0; i < nums.length; i++) {
    const diff = target - nums[i];
    if (seen.has(diff)) return [seen.get(diff), i];
    seen.set(nums[i], i);
  }
  return [];
}`,
			description: 'Diberikan array integer `nums` dan integer `target`, kembalikan indeks dua angka sedemikian rupa sehingga jumlah keduanya sama dengan `target`. Asumsikan tepat ada 1 solusi unik.',
			testCases: [
				{ input: [[2, 7, 11, 15], 9], expected: [0, 1], description: 'nums = [2,7,11,15], target = 9' },
				{ input: [[3, 2, 4], 6], expected: [1, 2], description: 'nums = [3,2,4], target = 6' },
				{ input: [[3, 3], 6], expected: [0, 1], description: 'nums = [3,3], target = 6' },
			],
		},
		{
			slug: 'valid-anagram',
			title: 'Valid Anagram (Frequency Histogram)',
			difficulty: 'Easy',
			category: 'Arrays & Hashing',
			backendUse: 'Payload deduplication & fuzzy request fingerprinting.',
			timeTarget: 'O(N)',
			spaceTarget: 'O(1) [26 Chars]',
			fnName: 'isAnagram',
			starterCode: `function isAnagram(s, t) {
  // Hitung frekuensi karakter s dan t
  if (s.length !== t.length) return false;
  const count = {};
  for (const c of s) count[c] = (count[c] || 0) + 1;
  for (const c of t) {
    if (!count[c]) return false;
    count[c]--;
  }
  return true;
}`,
			solutionCode: `function isAnagram(s, t) {
  if (s.length !== t.length) return false;
  const count = {};
  for (const c of s) count[c] = (count[c] || 0) + 1;
  for (const c of t) {
    if (!count[c]) return false;
    count[c]--;
  }
  return true;
}`,
			description: 'Diberikan dua string `s` dan `t`, kembalikan `true` jika `t` adalah anagram dari `s`, dan `false` jika bukan.',
			testCases: [
				{ input: ['anagram', 'nagaram'], expected: true, description: 's = "anagram", t = "nagaram"' },
				{ input: ['rat', 'car'], expected: false, description: 's = "rat", t = "car"' },
				{ input: ['aacc', 'ccac'], expected: false, description: 's = "aacc", t = "ccac"' },
			],
		},
		{
			slug: 'valid-parentheses',
			title: 'Valid Parentheses (Compiler AST Stack)',
			difficulty: 'Easy',
			category: 'Stack',
			backendUse: 'JSON parser validator, SQL AST syntax tree verifier, dan template compiler.',
			timeTarget: 'O(N)',
			spaceTarget: 'O(N)',
			fnName: 'isValid',
			starterCode: `function isValid(s) {
  // Gunakan LIFO Stack
  const stack = [];
  const map = { ')': '(', '}': '{', ']': '[' };
  for (const c of s) {
    if (c === '(' || c === '{' || c === '[') {
      stack.push(c);
    } else {
      if (stack.pop() !== map[c]) return false;
    }
  }
  return stack.length === 0;
}`,
			solutionCode: `function isValid(s) {
  const stack = [];
  const map = { ')': '(', '}': '{', ']': '[' };
  for (const c of s) {
    if (c === '(' || c === '{' || c === '[') stack.push(c);
    else if (stack.pop() !== map[c]) return false;
  }
  return stack.length === 0;
}`,
			description: 'Diberikan string `s` yang hanya berisi karakter `(`, `)`, `{`, `}`, `[`, dan `]`, tentukan apakah string input tersebut valid (kurung dibuka harus ditutup dengan urutan yang benar).',
			testCases: [
				{ input: ['()'], expected: true, description: 's = "()"' },
				{ input: ['()[]{}'], expected: true, description: 's = "()[]{}"' },
				{ input: ['(]'], expected: false, description: 's = "(]"' },
				{ input: ['([)]'], expected: false, description: 's = "([)]"' },
				{ input: ['{[]}'], expected: true, description: 's = "{[]}"' },
			],
		},
		{
			slug: 'best-time-to-buy-and-sell-stock',
			title: 'Best Time to Buy and Sell Stock',
			difficulty: 'Easy',
			category: 'Sliding Window',
			backendUse: 'Financial pricing engine & exchange arbitrage margin tracker.',
			timeTarget: 'O(N)',
			spaceTarget: 'O(1)',
			fnName: 'maxProfit',
			starterCode: `function maxProfit(prices) {
  // Single-pass sliding minimum
  let minPrice = Infinity;
  let maxProfit = 0;
  for (const p of prices) {
    if (p < minPrice) minPrice = p;
    else if (p - minPrice > maxProfit) maxProfit = p - minPrice;
  }
  return maxProfit;
}`,
			solutionCode: `function maxProfit(prices) {
  let minP = Infinity, profit = 0;
  for (const p of prices) {
    if (p < minP) minP = p;
    else if (p - minP > profit) profit = p - minP;
  }
  return profit;
}`,
			description: 'Diberikan array `prices` di mana `prices[i]` adalah harga saham pada hari ke-`i`. Temukan profit maksimum yang bisa Anda peroleh dengan memilih satu hari beli dan satu hari jual di masa depan.',
			testCases: [
				{ input: [[7, 1, 5, 3, 6, 4]], expected: 5, description: 'prices = [7,1,5,3,6,4] (buy @ 1, sell @ 6)' },
				{ input: [[7, 6, 4, 3, 1]], expected: 0, description: 'prices = [7,6,4,3,1] (no profit)' },
				{ input: [[2, 4, 1]], expected: 2, description: 'prices = [2,4,1] (buy @ 2, sell @ 4)' },
			],
		},
		{
			slug: 'longest-substring-without-repeating',
			title: 'Longest Substring Without Repeating Chars',
			difficulty: 'Medium',
			category: 'Sliding Window',
			backendUse: 'Network packet stream deduplication & token chunking optimizer.',
			timeTarget: 'O(N)',
			spaceTarget: 'O(min(N, M))',
			fnName: 'lengthOfLongestSubstring',
			starterCode: `function lengthOfLongestSubstring(s) {
  // Sliding window [left ... right] dengan last seen index Map
  const map = new Map();
  let maxLen = 0;
  let left = 0;
  for (let right = 0; right < s.length; right++) {
    const c = s[right];
    if (map.has(c) && map.get(c) >= left) {
      left = map.get(c) + 1;
    }
    map.set(c, right);
    maxLen = Math.max(maxLen, right - left + 1);
  }
  return maxLen;
}`,
			solutionCode: `function lengthOfLongestSubstring(s) {
  const map = new Map();
  let max = 0, l = 0;
  for (let r = 0; r < s.length; r++) {
    if (map.has(s[r]) && map.get(s[r]) >= l) l = map.get(s[r]) + 1;
    map.set(s[r], r);
    max = Math.max(max, r - l + 1);
  }
  return max;
}`,
			description: 'Diberikan sebuah string `s`, cari panjang substring terpanjang tanpa karakter berulang.',
			testCases: [
				{ input: ['abcabcbb'], expected: 3, description: 's = "abcabcbb" -> "abc"' },
				{ input: ['bbbbb'], expected: 1, description: 's = "bbbbb" -> "b"' },
				{ input: ['pwwkew'], expected: 3, description: 's = "pwwkew" -> "wke"' },
				{ input: [''], expected: 0, description: 's = "" -> 0' },
			],
		},
		{
			slug: 'lru-cache-simulation',
			title: 'LRU Cache Eviction Policy',
			difficulty: 'Medium',
			category: 'Linked List & Map',
			backendUse: 'Redis volatile-lru engine, Memcached, dan kernel page replacement.',
			timeTarget: 'O(1) get & put',
			spaceTarget: 'O(Capacity)',
			fnName: 'runLruScenario',
			starterCode: `function runLruScenario(capacity, operations) {
  // Simulasi LRU Cache get dan put.
  // JavaScript Map mempertahankan insertion order keys:
  // map.delete(key) lalu map.set(key, val) memindahkannya ke paling baru (MRU).
  const cache = new Map();
  const results = [];
  
  for (const op of operations) {
    if (op.type === 'put') {
      if (cache.has(op.key)) cache.delete(op.key);
      else if (cache.size >= capacity) {
        // Evict LRU (first key in map)
        const lruKey = cache.keys().next().value;
        cache.delete(lruKey);
      }
      cache.set(op.key, op.val);
      results.push(null);
    } else if (op.type === 'get') {
      if (!cache.has(op.key)) {
        results.push(-1);
      } else {
        const val = cache.get(op.key);
        cache.delete(op.key);
        cache.set(op.key, val); // Mark as most recently used
        results.push(val);
      }
    }
  }
  return results;
}`,
			solutionCode: `function runLruScenario(capacity, operations) {
  const cache = new Map();
  const res = [];
  for (const op of operations) {
    if (op.type === 'put') {
      if (cache.has(op.key)) cache.delete(op.key);
      else if (cache.size >= capacity) cache.delete(cache.keys().next().value);
      cache.set(op.key, op.val);
      res.push(null);
    } else {
      if (!cache.has(op.key)) res.push(-1);
      else {
        const v = cache.get(op.key);
        cache.delete(op.key);
        cache.set(op.key, v);
        res.push(v);
      }
    }
  }
  return res;
}`,
			description: 'Implementasikan struktur data Least Recently Used (LRU) Cache yang mendukung operasi `get(key)` dan `put(key, val)` dalam waktu rata-rata $O(1)$. Bila kapasitas penuh, elemen yang paling jarang diakses wajib didepak.',
			testCases: [
				{
					input: [
						2,
						[
							{ type: 'put', key: 1, val: 1 },
							{ type: 'put', key: 2, val: 2 },
							{ type: 'get', key: 1 },
							{ type: 'put', key: 3, val: 3 },
							{ type: 'get', key: 2 },
							{ type: 'put', key: 4, val: 4 },
							{ type: 'get', key: 1 },
							{ type: 'get', key: 3 },
							{ type: 'get', key: 4 },
						],
					],
					expected: [null, null, 1, null, -1, null, -1, 3, 4],
					description: 'Cap 2: evicts key 2, then key 1',
				},
			],
		},
	];

	let selectedProblem = $state<Problem>(PROBLEMS[0]);
	let userCode = $state(PROBLEMS[0].starterCode);
	let activeCategory = $state('All');

	let isRunning = $state(false);
	let testResults = $state<
		{ index: number; description: string; passed: boolean; actual: any; expected: any; error?: string; durationMs: number }[]
	>([]);
	let overallStatus = $state<'IDLE' | 'PASSED' | 'FAILED' | 'ERROR'>('IDLE');
	let lastRuntime = $state<number>(0);

	// D1 Remote Progress State
	let solvedSlugs = $state<string[]>([]);
	let userProfile = $state<{ userId?: string; userName?: string; isAuth?: boolean }>({});
	let isSaving = $state(false);

	let categories = $derived(['All', ...new Set(PROBLEMS.map((p) => p.category))]);

	let filteredProblems = $derived(
		activeCategory === 'All' ? PROBLEMS : PROBLEMS.filter((p) => p.category === activeCategory)
	);

	function selectProblem(p: Problem) {
		selectedProblem = p;
		userCode = p.starterCode;
		testResults = [];
		overallStatus = 'IDLE';
	}

	async function fetchProgress() {
		try {
			const res = await fetch('/api/tools/algo-progress');
			if (res.ok) {
				const data = await res.json();
				solvedSlugs = data.solvedSlugs || [];
				userProfile = {
					userId: data.userId,
					userName: data.userName,
					isAuth: data.isAuth,
				};
			}
		} catch (e) {
			console.error('Failed to load progress', e);
		}
	}

	onMount(() => {
		fetchProgress();
	});

	function deepEqual(a: any, b: any): boolean {
		if (a === b) return true;
		if (typeof a !== typeof b) return false;
		if (typeof a !== 'object' || a === null || b === null) return false;
		if (Array.isArray(a) !== Array.isArray(b)) return false;
		if (Array.isArray(a)) {
			if (a.length !== b.length) return false;
			return a.every((val, idx) => deepEqual(val, b[idx]));
		}
		const keysA = Object.keys(a);
		const keysB = Object.keys(b);
		if (keysA.length !== keysB.length) return false;
		return keysA.every((k) => deepEqual(a[k], b[k]));
	}

	async function runCode() {
		isRunning = true;
		testResults = [];
		overallStatus = 'IDLE';

		await new Promise((r) => setTimeout(r, 60)); // let UI update

		try {
			// Construct executor
			const wrapped = `
				${userCode}
				return ${selectedProblem.fnName};
			`;
			const fn = new Function(wrapped)();

			let allPassed = true;
			let totalDuration = 0;
			const results = [];

			for (let i = 0; i < selectedProblem.testCases.length; i++) {
				const tc = selectedProblem.testCases[i];
				const clonedInput = JSON.parse(JSON.stringify(tc.input));
				const t0 = performance.now();
				let actual: any;
				let err: string | undefined;

				try {
					actual = fn(...clonedInput);
				} catch (e: any) {
					err = e.message || String(e);
				}
				const t1 = performance.now();
				const duration = Math.round((t1 - t0) * 1000) / 1000;
				totalDuration += duration;

				const passed = !err && deepEqual(actual, tc.expected);
				if (!passed) allPassed = false;

				results.push({
					index: i + 1,
					description: tc.description,
					passed,
					actual,
					expected: tc.expected,
					error: err,
					durationMs: duration,
				});
			}

			testResults = results;
			lastRuntime = Math.round(totalDuration * 100) / 100;
			overallStatus = allPassed ? 'PASSED' : 'FAILED';

			if (allPassed) {
				addToast(`Semua test case lolos! (${lastRuntime}ms)`, 'success');
			} else {
				addToast(`Beberapa test case gagal. Cek detail di bawah.`, 'error');
			}
		} catch (err: any) {
			overallStatus = 'ERROR';
			addToast(`Syntax / Runtime Error: ${err.message}`, 'error');
		} finally {
			isRunning = false;
		}
	}

	async function submitSolution() {
		await runCode();
		if (overallStatus !== 'PASSED' && overallStatus !== 'FAILED') return;

		isSaving = true;
		try {
			const passedCount = testResults.filter((r) => r.passed).length;
			const totalCount = testResults.length;

			const res = await fetch('/api/tools/algo-progress', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					problem_slug: selectedProblem.slug,
					language: 'javascript',
					code: userCode,
					status: overallStatus,
					runtime_ms: lastRuntime,
					tests_passed: passedCount,
					total_tests: totalCount,
				}),
			});

			if (res.ok) {
				if (overallStatus === 'PASSED' && !solvedSlugs.includes(selectedProblem.slug)) {
					solvedSlugs = [...solvedSlugs, selectedProblem.slug];
				}
				addToast('Progress berhasil disimpan ke D1 Database!', 'info');
			}
		} catch (e) {
			console.error('Failed to submit progress', e);
		} finally {
			isSaving = false;
		}
	}

	function resetCode() {
		userCode = selectedProblem.starterCode;
		testResults = [];
		overallStatus = 'IDLE';
		addToast('Code template di-reset.', 'info');
	}
</script>

<svelte:head>
	<title>NeetCode / AlgoArena DSA Runner | NextWork</title>
</svelte:head>

<div class="algo-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="user-chip mono">
			👤 {userProfile.userName || 'Builder'} ({solvedSlugs.length} / {PROBLEMS.length} SOLVED)
		</div>
	</div>

	<header class="header">
		<div class="header-pre">DATA STRUCTURES & ALGORITHMS · NEETCODE 150 · D1 PERSISTENCE</div>
		<h1 class="page-title">NeetCode / AlgoArena DSA Runner</h1>
		<p class="page-subtitle">
			Latihan problem solving algoritma & struktur data kelas interview FAANG/Unicorn. Dilengkapi analisis <strong>Big-O Complexity</strong>, kaitan langsung ke sistem backend produksi, live in-browser test runner, dan pencatatan progress otomatis ke Cloudflare D1.
		</p>
	</header>

	<!-- Problem Selector & Categories -->
	<div class="category-tabs">
		{#each categories as cat}
			<button
				type="button"
				class="cat-btn"
				class:cat-active={activeCategory === cat}
				onclick={() => activeCategory = cat}
			>
				{cat}
			</button>
		{/each}
	</div>

	<div class="problems-grid">
		{#each filteredProblems as prob}
			<button
				type="button"
				class="prob-card"
				class:prob-selected={selectedProblem.slug === prob.slug}
				class:prob-solved={solvedSlugs.includes(prob.slug)}
				onclick={() => selectProblem(prob)}
			>
				<div class="prob-head">
					<span class="diff-tag diff-{prob.difficulty.toLowerCase()}">{prob.difficulty}</span>
					{#if solvedSlugs.includes(prob.slug)}
						<span class="solved-badge">✓ SOLVED</span>
					{/if}
				</div>
				<h4 class="prob-title">{prob.title}</h4>
				<div class="prob-cat mono">{prob.category} · {prob.timeTarget}</div>
			</button>
		{/each}
	</div>

	<!-- Main Workspace Split -->
	<div class="workspace">
		<!-- Left: Problem Spec -->
		<div class="spec-panel">
			<div class="panel-head">
				<h2 class="problem-h2">{selectedProblem.title}</h2>
				<span class="diff-tag diff-{selectedProblem.difficulty.toLowerCase()}">
					{selectedProblem.difficulty}
				</span>
			</div>

			<div class="meta-row">
				<div class="meta-chip">
					<span class="m-lbl">Time Target:</span>
					<strong class="mono">{selectedProblem.timeTarget}</strong>
				</div>
				<div class="meta-chip">
					<span class="m-lbl">Space Target:</span>
					<strong class="mono">{selectedProblem.spaceTarget}</strong>
				</div>
				<div class="meta-chip">
					<span class="m-lbl">Category:</span>
					<strong>{selectedProblem.category}</strong>
				</div>
			</div>

			<div class="desc-box">
				<h4 class="sub-h">Deskripsi Problem:</h4>
				<p class="desc-text">{selectedProblem.description}</p>
			</div>

			<div class="backend-box">
				<h4 class="sub-h">🏢 Relevansi di Arsitektur Backend:</h4>
				<p class="backend-text">{selectedProblem.backendUse}</p>
			</div>

			<!-- Test Case Examples -->
			<div class="examples-box">
				<h4 class="sub-h">Contoh Test Cases:</h4>
				{#each selectedProblem.testCases as tc, idx}
					<div class="example-item">
						<span class="ex-lbl mono">Case {idx + 1}: {tc.description}</span>
						<div class="ex-code mono">
							Input: {JSON.stringify(tc.input)}<br />
							Expected: {JSON.stringify(tc.expected)}
						</div>
					</div>
				{/each}
			</div>
		</div>

		<!-- Right: Code Editor & Test Results -->
		<div class="editor-panel">
			<div class="editor-head">
				<div class="editor-title mono">JavaScript Solution ({selectedProblem.fnName})</div>
				<div class="btn-group">
					<button type="button" class="btn-tool" onclick={resetCode}>🔄 Reset Template</button>
				</div>
			</div>

			<textarea
				class="code-textarea mono"
				bind:value={userCode}
				spellcheck="false"
				rows="14"
			></textarea>

			<div class="action-bar">
				<button
					type="button"
					class="btn-run"
					disabled={isRunning}
					onclick={runCode}
				>
					{isRunning ? '⏳ Running Tests...' : '▶ Run Test Cases'}
				</button>

				<button
					type="button"
					class="btn-submit"
					disabled={isRunning || isSaving}
					onclick={submitSolution}
				>
					{isSaving ? '💾 Saving to D1...' : '🚀 Submit Solution (Record to D1)'}
				</button>
			</div>

			<!-- Results Output Window -->
			<div class="results-window">
				<div class="results-head">
					<span class="res-title mono">TEST CASE EXECUTION SUMMARY</span>
					{#if overallStatus === 'PASSED'}
						<span class="badge-status status-pass">ALL TESTS PASSED ({lastRuntime}ms)</span>
					{:else if overallStatus === 'FAILED'}
						<span class="badge-status status-fail">FAILED SOME TESTS</span>
					{:else if overallStatus === 'ERROR'}
						<span class="badge-status status-fail">RUNTIME ERROR</span>
					{:else}
						<span class="badge-status status-idle">IDLE</span>
					{/if}
				</div>

				<div class="results-body">
					{#if testResults.length === 0}
						<div class="res-empty">Klik "Run Test Cases" atau "Submit Solution" untuk memverifikasi kode Anda.</div>
					{:else}
						<div class="tc-list">
							{#each testResults as tc}
								<div class="tc-card" class:tc-pass={tc.passed} class:tc-fail={!tc.passed}>
									<div class="tc-head">
										<span class="tc-num mono">Case {tc.index}: {tc.description}</span>
										<span class="tc-stat mono">{tc.passed ? '✓ PASSED' : '✗ FAILED'} ({tc.durationMs}ms)</span>
									</div>
									{#if !tc.passed}
										<div class="tc-diff mono">
											{#if tc.error}
												<div class="diff-err">Error: {tc.error}</div>
											{:else}
												<div>Expected: <strong>{JSON.stringify(tc.expected)}</strong></div>
												<div>Actual: <strong class="val-bad">{JSON.stringify(tc.actual)}</strong></div>
											{/if}
										</div>
									{/if}
								</div>
							{/each}
						</div>
					{/if}
				</div>
			</div>
		</div>
	</div>
</div>

<style>
	.algo-page {
		max-width: 1300px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.top-nav {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.5rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.85rem;
	}

	.btn-back {
		font-size: 0.85rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
	}

	.user-chip {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.3rem 0.7rem;
		border-radius: 4px;
	}

	.header {
		margin-bottom: 1.5rem;
	}

	.header-pre {
		font-size: 0.72rem;
		font-weight: 700;
		color: #b8860b;
		letter-spacing: 1px;
		text-transform: uppercase;
		margin-bottom: 0.35rem;
	}

	.page-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2rem;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
		font-weight: 700;
	}

	.page-subtitle {
		font-size: 0.95rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0;
	}

	.category-tabs {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
		margin-bottom: 1rem;
	}

	.cat-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.75rem;
		font-size: 0.78rem;
		font-weight: 600;
		color: #4a5568;
		cursor: pointer;
	}

	.cat-btn.cat-active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.problems-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
		gap: 0.75rem;
		margin-bottom: 1.5rem;
	}

	.prob-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		text-align: left;
		cursor: pointer;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		transition: all 0.15s;
	}

	.prob-card:hover {
		border-color: #1e3a5f;
	}

	.prob-selected {
		border-color: #1e3a5f;
		background: #f8f6f1;
		box-shadow: 0 0 0 1px #1e3a5f;
	}

	.prob-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.diff-tag {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.diff-easy { background: #dcfce7; color: #166534; }
	.diff-medium { background: #fef9c3; color: #854d0e; }
	.diff-hard { background: #fee2e2; color: #991b1b; }

	.solved-badge {
		font-size: 0.65rem;
		font-weight: 800;
		background: #2d7a4f;
		color: #ffffff;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.prob-title {
		font-size: 0.88rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.prob-cat {
		font-size: 0.7rem;
		color: #718096;
	}

	/* Workspace */
	.workspace {
		display: grid;
		grid-template-columns: 1fr 1.25fr;
		gap: 1.5rem;
	}

	@media (max-width: 900px) {
		.workspace { grid-template-columns: 1fr; }
	}

	.spec-panel {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 1.1rem;
	}

	.panel-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.problem-h2 {
		font-size: 1.2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.meta-row {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.meta-chip {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.6rem;
		font-size: 0.72rem;
		display: flex;
		gap: 0.35rem;
		align-items: center;
	}

	.m-lbl { color: #718096; font-weight: 600; }

	.sub-h {
		font-size: 0.78rem;
		font-weight: 800;
		color: #1e3a5f;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		margin: 0 0 0.35rem;
	}

	.desc-text {
		font-size: 0.85rem;
		color: #2d3748;
		line-height: 1.5;
		margin: 0;
	}

	.backend-box {
		background: #f8f6f1;
		border-left: 3px solid #1e3a5f;
		padding: 0.75rem;
		border-radius: 0 4px 4px 0;
	}

	.backend-text {
		font-size: 0.82rem;
		color: #2d3748;
		line-height: 1.45;
		margin: 0;
	}

	.examples-box {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.example-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.6rem 0.8rem;
	}

	.ex-lbl { font-size: 0.72rem; font-weight: 700; color: #4a5568; display: block; margin-bottom: 0.25rem; }
	.ex-code { font-size: 0.72rem; color: #1e3a5f; line-height: 1.4; }

	/* Editor Panel */
	.editor-panel {
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
	}

	.editor-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.editor-title {
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
	}

	.btn-tool {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.25rem 0.6rem;
		font-size: 0.72rem;
		font-weight: 600;
		cursor: pointer;
	}

	.code-textarea {
		width: 100%;
		background: #1e293b;
		color: #f8fafc;
		border: 1px solid #334155;
		border-radius: 6px;
		padding: 1rem;
		font-size: 0.85rem;
		line-height: 1.5;
		resize: vertical;
		outline: none;
		box-sizing: border-box;
	}

	.action-bar {
		display: flex;
		gap: 0.6rem;
	}

	.btn-run {
		flex: 1;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.6rem 1rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-submit {
		flex: 1.25;
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.6rem 1rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-run:disabled, .btn-submit:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	/* Results Window */
	.results-window {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
	}

	.results-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.85rem;
		border-bottom: 1px solid #edf2f7;
		padding-bottom: 0.5rem;
	}

	.res-title {
		font-size: 0.72rem;
		font-weight: 800;
		color: #718096;
	}

	.badge-status {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.status-pass { background: #dcfce7; color: #166534; }
	.status-fail { background: #fee2e2; color: #991b1b; }
	.status-idle { background: #f1f5f9; color: #64748b; }

	.res-empty {
		font-size: 0.8rem;
		color: #a0aec0;
		text-align: center;
		padding: 1.5rem;
	}

	.tc-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.tc-card {
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.6rem 0.8rem;
	}

	.tc-pass {
		background: #f0fdf4;
		border-color: #bbf7d0;
	}

	.tc-fail {
		background: #fef2f2;
		border-color: #fecaca;
	}

	.tc-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.tc-num { font-size: 0.75rem; font-weight: 700; color: #2d3748; }
	.tc-stat { font-size: 0.72rem; font-weight: 800; }
	.tc-pass .tc-stat { color: #166534; }
	.tc-fail .tc-stat { color: #991b1b; }

	.tc-diff {
		font-size: 0.72rem;
		margin-top: 0.4rem;
		border-top: 1px dashed #f87171;
		padding-top: 0.4rem;
	}

	.val-bad { color: #dc2626; }
	.diff-err { color: #dc2626; font-weight: 700; }
	.mono { font-family: monospace; }
</style>
