<script lang="ts">
	import { still } from './motion.ts';

	/** Swaps light and dark. app.html applies the saved choice before the page shows. */
	function swap() {
		const root = document.documentElement;
		const now =
			root.dataset.theme ??
			(matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
		const next = now === 'dark' ? 'light' : 'dark';
		localStorage.setItem('theme', next);
		const apply = () => (root.dataset.theme = next);
		// Fades the whole page from one theme to the other where the browser can.
		if (document.startViewTransition && !still()) document.startViewTransition(apply);
		else apply();
	}
</script>

<button aria-label="Switch between light and dark" onclick={swap}>
	<svg class="light" viewBox="0 0 24 24" aria-hidden="true">
		<path d="M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5Z" fill="currentColor" />
	</svg>
	<svg class="dark" viewBox="0 0 24 24" aria-hidden="true">
		<circle cx="12" cy="12" r="5" fill="currentColor" />
		<path
			d="M12 2v2M12 20v2M2 12h2M20 12h2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
			stroke="currentColor"
			stroke-width="2.2"
			stroke-linecap="round"
		/>
	</svg>
</button>

<style>
	button {
		display: grid;
		place-items: center;
		width: 2.75rem;
		height: 2.75rem;
		padding: 0;
		margin-inline-end: -0.75rem;
		border-radius: 50%;
	}

	svg {
		width: 1.375rem;
	}
</style>
