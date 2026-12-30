<script lang="ts">
	import { site } from './content.ts';

	let command: HTMLElement;
	let label = $state('Copy');

	async function copy() {
		try {
			await navigator.clipboard.writeText(site.install);
			label = 'Copied';
			setTimeout(() => (label = 'Copy'), 2000);
		} catch (error) {
			// Some browsers refuse; with the command selected, Command-C still works.
			console.warn('Copying was refused', error);
			getSelection()?.selectAllChildren(command);
			label = 'Press ⌘C';
		}
	}
</script>

<div class="install">
	<!-- Scrolls sideways on phones, so the keyboard has to reach it. -->
	<!-- svelte-ignore a11y_no_noninteractive_tabindex -->
	<pre tabindex="0" role="region" aria-label="Install command"><code bind:this={command}>{site.install}</code></pre>
	<button class="solid" onclick={copy}><span role="status">{label}</span></button>
</div>

<style>
	.install {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		width: 100%;
		max-width: 63rem;
		padding: 0.5rem 0.5rem 0.5rem 1.5rem;
		border-radius: 999px;
		background: #fff;
		color: var(--forest);
	}

	pre {
		flex: 1;
		min-width: 0;
		margin: 0;
		overflow-x: auto;
		font-size: 1rem;
		line-height: 2.5;
		scrollbar-width: none;
	}

	button {
		flex: none;
		min-width: 6.75rem;
	}
</style>
