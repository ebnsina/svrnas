<script lang="ts">
	import { site } from './content.ts';
	import CopyButton from './ui/CopyButton.svelte';
</script>

<div class="install">
	<!-- Scrolls sideways on phones, so the keyboard has to reach it. -->
	<!-- svelte-ignore a11y_no_noninteractive_tabindex -->
	<pre tabindex="0" role="region" aria-label="Install command"><code>{site.install}</code></pre>
	<CopyButton text={site.install} label="Copy install command" variant="ghost" square />
</div>

<style>
	.install {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		box-sizing: border-box;
		width: 100%;
		max-width: 47rem;
		padding: 0.375rem 0.375rem 0.375rem 1rem;
		background: var(--kit-fill);
		text-align: start;
	}

	pre {
		flex: 1;
		min-width: 0;
		margin: 0;
		padding-block: 0.625rem;
		overflow-x: auto;
		font-family: var(--font-code);
		font-size: 0.875rem;
		line-height: 1.5;
		scrollbar-width: none;
	}

	code {
		font-size: inherit;
	}
</style>
