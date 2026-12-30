<script lang="ts">
	import { follow } from './motion.ts';

	/** The Svrnas mascot, with the same shapes as Mascot.swift. */
	let { color = '#fff' }: { color?: string } = $props();
</script>

<svg class="character" viewBox="0 0 100 100" aria-hidden="true" fill={color} {@attach follow}>
	<rect x="8" y="8" width="84" height="54" rx="23" />
	<rect x="8" y="66" width="84" height="28" rx="14" />
	<g fill="var(--eye, var(--forest))">
		<circle cx="75" cy="80" r="5" />
		<g class="look">
			<g class="blink">
				<rect x="33" y="26" width="10" height="22" rx="5" />
				<rect x="57" y="26" width="10" height="22" rx="5" />
			</g>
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

	.blink {
		transform-origin: 50px 37px;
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
