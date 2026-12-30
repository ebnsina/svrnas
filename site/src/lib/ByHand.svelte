<script lang="ts">
	import Character from './Character.svelte';
	import { scrub } from './motion.ts';

	// In pieces, so a line never breaks inside one.
	const parts = ['ssh', '-i ~/.ssh/blog_ed25519', '-p 2222', 'ubuntu@blog.example.com'];
	const total = parts.join(' ').length;
	const starts = parts.map((_, index) => parts.slice(0, index).join(' ').length + (index ? 1 : 0));

	// All typed until the page is running, so nothing is missing without JavaScript.
	let progress = $state(1);
	const typed = $derived(Math.round(Math.min(1, progress / 0.72) * total));
	const shown = (index: number) => Math.max(0, typed - starts[index]);
</script>

<!-- The scene stays on screen while the page scrolls past it, and the scroll does the typing. -->
<section aria-labelledby="hand-title" {@attach scrub((value) => (progress = value))}>
	<div class="scene">
		<h2 id="hand-title">The same login, by hand</h2>
		<p class="command">
			<code
				>{#each parts as part, index (part)}<span
						>{part.slice(0, shown(index))}<span class="rest">{part.slice(shown(index))}</span></span
					>{' '}{/each}</code
			>
		</p>
		<p class="count"><b>{typed} characters,</b> if you remember them all.</p>
		<p class={['click', { on: progress > 0.8 }]}>
			<span class="friend"><Character color="var(--forest)" /></span>
			Or one click.
		</p>
	</div>
</section>

<style>
	.scene {
		display: flex;
		flex-direction: column;
		justify-content: center;
		min-height: 100svh;
		padding: 4rem var(--side);
	}

	h2 {
		font-size: clamp(1.75rem, 3vw, 3rem);
	}

	.command {
		margin-block: clamp(1.5rem, 4vh, 2.5rem);
		color: var(--mint);
	}

	code {
		font-size: clamp(min(1.5rem, 6.1vw), 5.4vw, 6rem);
		letter-spacing: -0.06em;
		line-height: 1.12;
	}

	code > span {
		display: inline-block;
	}

	.rest {
		opacity: 0;
	}

	.count {
		font-size: clamp(1.25rem, 2.2vw, 2rem);
		line-height: 1.2;
		font-variant-numeric: tabular-nums;
	}

	.count b {
		font: 400 1.15em/1 var(--display);
	}

	.click {
		display: flex;
		align-items: center;
		align-self: start;
		gap: 1.25rem;
		margin-top: clamp(1.5rem, 5vh, 3rem);
		padding: 0.75rem 2rem 0.75rem 1rem;
		border-radius: 999px;
		background: var(--mint);
		color: var(--forest);
		font: 400 clamp(1.75rem, 4.4vw, 4.25rem) / 1 var(--display);
	}

	/* White doesn't show on mint, so here it is dark. */
	.friend {
		--eye: var(--mint);
		flex: none;
		width: 1.35em;
	}

	@media (prefers-reduced-motion: no-preference) {
		section {
			height: 280vh;
		}

		.scene {
			position: sticky;
			top: 0;
		}

		.click {
			scale: 0;
			transform-origin: 0 100%;
			transition: scale 200ms var(--ease);
		}

		.click.on {
			scale: 1;
			transition: scale 600ms var(--spring);
		}
	}
</style>
