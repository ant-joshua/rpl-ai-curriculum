<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';

	onMount(() => {
		goto('/whiteboard?mode=challenge&challenge=hug-of-death');
	});
</script>

<svelte:head>
	<title>Interactive System Design Challenges | NextWork Whiteboard</title>
</svelte:head>

<div class="redirect-container">
	<div class="redirect-card">
		<div class="spinner"></div>
		<h2>Mengarahkan ke NextWork Whiteboard Challenges...</h2>
		<p>Modul tantangan arsitektur telah diintegrasikan langsung ke dalam studio Whiteboard utama.</p>
		<a href="/whiteboard?mode=challenge&challenge=hug-of-death" class="btn-direct">
			Buka Langsung di Whiteboard Studio →
		</a>
	</div>
</div>

<style>
	.redirect-container {
		display: flex;
		align-items: center;
		justify-content: center;
		min-height: 80vh;
		background: #f8f6f1;
		font-family: 'Inter', system-ui, sans-serif;
		padding: 2rem;
	}
	.redirect-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 12px;
		padding: 2.5rem;
		max-width: 480px;
		text-align: center;
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 1rem;
		box-shadow: 0 4px 16px rgba(30, 58, 95, 0.06);
	}
	.spinner {
		width: 40px;
		height: 40px;
		border: 3px solid #ded8cc;
		border-top-color: #1e3a5f;
		border-radius: 50%;
		animation: spin 0.8s linear infinite;
	}
	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}
	h2 {
		font-size: 1.25rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}
	p {
		font-size: 0.9rem;
		color: #475569;
		margin: 0;
		line-height: 1.5;
	}
	.btn-direct {
		margin-top: 0.5rem;
		display: inline-block;
		padding: 0.65rem 1.25rem;
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 8px;
		font-weight: 700;
		font-size: 0.85rem;
		text-decoration: none;
		transition: background 0.15s ease;
	}
	.btn-direct:hover {
		background: #162a45;
	}
</style>
