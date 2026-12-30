<script lang="ts" module>
	export type Kind = 'server' | 'blog' | 'database' | 'media' | 'staging';

	/** Where each one's eyes sit: the middle between them. */
	const eyes: Record<Kind, [number, number]> = {
		server: [50, 37],
		blog: [52, 42],
		database: [50, 46],
		media: [42, 52],
		staging: [50, 56]
	};
	const blinks: Record<Kind, string> = {
		server: '-1s',
		blog: '-3.4s',
		database: '-0.2s',
		media: '-4.1s',
		staging: '-2.3s'
	};
</script>

<script lang="ts">
	import { follow } from './motion.ts';

	/** The Svrnas family. `server` is the logo, with the same shapes as Mascot.swift. */
	let { kind = 'server', color = '#fff' }: { kind?: Kind; color?: string } = $props();
</script>

<svg class="character" viewBox="0 0 100 100" aria-hidden="true" fill={color} {@attach follow}>
	{#if kind === 'server'}
		<rect x="8" y="8" width="84" height="54" rx="23" />
		<rect x="8" y="66" width="84" height="28" rx="14" />
		<circle cx="75" cy="80" r="5" fill="var(--eye, var(--plum))" />
	{:else if kind === 'blog'}
		<path d="M34 10H68A29 32 0 0 1 68 76H48L27 95Q22 98 22 92V74A33 33 0 0 1 34 10Z" />
	{:else if kind === 'database'}
		<path d="M10 28C10 5 90 5 90 28V76C90 100 10 100 10 76Z" />
	{:else if kind === 'media'}
		<path d="M28 27 78 54 28 81Z" stroke={color} stroke-width="34" stroke-linejoin="round" />
	{:else}
		<rect x="40" y="13" width="20" height="24" rx="8" />
		<path d="M12 78C12 40 30 22 50 22S88 40 88 78Z" />
		<rect x="0" y="72" width="100" height="18" rx="9" />
	{/if}
	<g class="look" fill="var(--eye, var(--plum))">
		<g class="blink" style:animation-delay={blinks[kind]} style:transform-origin="0 {eyes[kind][1]}px">
			<rect x={eyes[kind][0] - 17} y={eyes[kind][1] - 11} width="10" height="22" rx="5" />
			<rect x={eyes[kind][0] + 7} y={eyes[kind][1] - 11} width="10" height="22" rx="5" />
		</g>
	</g>
</svg>

<style>
	svg {
		display: block;
		width: 100%;
		overflow: visible;
	}

	.look {
		translate: var(--look, 0 0);
		transition: translate 160ms var(--ease);
	}

	@media (prefers-reduced-motion: no-preference) {
		.blink {
			animation: blink 5s infinite;
		}
	}

	@keyframes blink {
		0%,
		95%,
		100% {
			scale: 1 1;
		}

		97.5% {
			scale: 1 0.08;
		}
	}
</style>
