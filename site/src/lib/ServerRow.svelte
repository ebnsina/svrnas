<script lang="ts">
	import type { Server } from './session.svelte.ts';

	/** A server as the app lists it. */
	let { server }: { server: Server } = $props();
</script>

<span class="row">
	<span class="tile" style:background={server.color} aria-hidden="true">{server.name[0]}</span>
	<span class="words">
		<strong>{server.name}</strong><small>{server.user}@{server.address}</small>
	</span>
</span>

<style>
	.row {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.tile {
		display: grid;
		flex: none;
		place-items: center;
		width: 2.375rem;
		height: 2.375rem;
		border-radius: 10px;
		color: #fff;
		font-weight: 700;
	}

	.words {
		display: grid;
		min-width: 0;
		line-height: 1.35;
	}

	strong {
		font-size: 0.9375rem;
		font-weight: 600;
	}

	small {
		overflow: hidden;
		color: var(--kit-ink-muted);
		font-size: 0.8125rem;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
</style>
