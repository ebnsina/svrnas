<script lang="ts">
	import { onMount } from 'svelte';
	import { asset } from '$app/paths';
	import Character from './Character.svelte';
	import Logo from './Logo.svelte';
	import { still } from './motion.ts';

	const steps = [
		{ title: 'Download and unzip', text: 'Open Svrnas.zip in your Downloads folder.' },
		{ title: 'Drag it to Applications', text: 'Then open it from there.' },
		{
			title: 'Allow it, just once',
			text: 'macOS blocks it the first time. Click Done, then Open Anyway in System Settings, under Privacy & Security.'
		},
		{ title: 'Look up', text: 'Your new friend is in the top bar, waiting for its first server.' }
	];
	// The film has one scene for each step. It rests on the last one, which is all there is without motion.
	const lengths = [2600, 2400, 2400];
	let scene = $state(steps.length - 1);
	let stage: HTMLElement;
	let take = 0;

	async function play() {
		const mine = ++take;
		for (const [index, length] of lengths.entries()) {
			scene = index;
			await new Promise((done) => setTimeout(done, length));
			if (mine !== take) return;
		}
		scene = steps.length - 1;
	}

	onMount(() => {
		if (still()) return;
		const watcher = new IntersectionObserver(
			([entry]) => {
				if (!entry.isIntersecting) return;
				watcher.disconnect();
				play();
			},
			{ threshold: 0.5 }
		);
		watcher.observe(stage);
		return () => {
			take++;
			watcher.disconnect();
		};
	});
</script>

<div class="film">
	<div>
		<ol>
			{#each steps as { title, text }, index (title)}
				<li class={{ now: scene === index }}>
					<b>{index + 1}</b>
					<div>
						<h3>{title}</h3>
						<p>{text}</p>
					</div>
				</li>
			{/each}
		</ol>
		<button class="again" onclick={play}>Play it again</button>
	</div>

	{#snippet pointer()}
		<svg class="pointer" viewBox="0 0 24 24"><path d="M4 2 20 12l-7 1.5L9.5 20Z" fill="#fff" stroke="var(--forest)" stroke-width="1.8" stroke-linejoin="round" /></svg>
	{/snippet}

	<div class={['stage', { done: scene === 3 }]} bind:this={stage} aria-hidden="true">
		<div class="bar"><b>Finder</b><span>File</span><span>Edit</span><span>View</span><span class="time">9:41</span></div>
		<div class="window">
			{#if scene === 0}
				<div class="button"><b>Download for Mac</b>{@render pointer()}</div>
				<p class="loading"><span></span></p>
				<p>Svrnas.zip</p>
			{:else if scene === 1}
				<div class="move">
					<div class="app"><span><Logo /></span>Svrnas{@render pointer()}</div>
					<div class="folder"><svg viewBox="0 0 100 100"><path d="M6 24a10 10 0 0 1 10-10h20l10 12h38a10 10 0 0 1 10 10v40a10 10 0 0 1-10 10H16A10 10 0 0 1 6 76Z" fill="var(--mint)" /></svg>Applications</div>
				</div>
			{:else}
				<p class="title">Privacy & Security</p>
				<p>“Svrnas” was blocked to protect your Mac.</p>
				<div class="button">
					<b>Open Anyway</b>
					{#if scene === 2}{@render pointer()}{/if}
				</div>
			{/if}
		</div>
		<div class="hero"><Character color="currentColor" /></div>
		<img src={asset('list.png')} alt="" width="692" height="664" loading="lazy" />
	</div>
</div>

<style>
	.film {
		display: grid;
		grid-template-columns: minmax(0, 1fr) minmax(0, 1.7fr);
		align-items: center;
		gap: 2rem 4rem;
	}

	ol {
		display: grid;
		gap: 0.5rem;
		margin: 0;
		padding: 0;
		list-style: none;
	}

	li {
		display: flex;
		gap: 1rem;
		margin-inline-start: -1rem;
		padding: 1rem;
		border-radius: 1.5rem;
		transition: background-color 300ms var(--ease);
	}

	li b {
		display: grid;
		flex: none;
		place-items: center;
		width: 2.5rem;
		height: 2.5rem;
		border-radius: 50%;
		background: #fff;
		color: var(--forest);
		font: 400 1.125rem/1 var(--display);
	}

	.now {
		background: rgb(255 255 255 / 0.1);
	}

	.now b {
		background: var(--mint);
	}

	h3 {
		margin: 0;
		font: 400 1.625rem/1.2 var(--display);
	}

	li p {
		margin-top: 0.25rem;
	}

	.again {
		min-height: 2.75rem;
		margin-top: 1rem;
		padding: 0;
		font-weight: 600;
		text-decoration: underline;
		text-underline-offset: 0.3em;
	}

	/* Everything inside is measured against the stage, so the film plays the same at any size. */
	.stage {
		container-type: size;
		position: relative;
		aspect-ratio: 16 / 11;
		overflow: hidden;
		border-radius: clamp(1rem, 2vw, 2rem);
		background: var(--mint);
		color: var(--forest);
	}

	.bar {
		position: absolute;
		inset: 0 0 auto;
		display: flex;
		align-items: center;
		gap: 2.4cqw;
		height: 7cqh;
		padding-inline: 3cqw;
		background: #fff;
		font-size: max(2cqw, 0.625rem);
	}

	.time {
		margin-inline-start: auto;
	}

	.window {
		position: absolute;
		inset: 30cqh 26cqw 0 5cqw;
		display: flex;
		flex-direction: column;
		align-items: start;
		gap: 2.6cqw;
		padding: 5cqw;
		border-radius: 2cqw 2cqw 0 0;
		background: var(--forest);
		color: #fff;
		font-size: max(2.2cqw, 0.75rem);
	}

	.title {
		font: 400 max(4cqw, 1.125rem) / 1.2 var(--display);
	}

	.button {
		position: relative;
	}

	.button b {
		display: block;
		padding: 1.8cqw 3.6cqw;
		border-radius: 10cqw;
		background: var(--mint);
		color: var(--forest);
		font-size: max(2.6cqw, 0.8125rem);
	}

	.pointer {
		position: absolute;
		top: 60%;
		left: 72%;
		width: 6cqw;
	}

	.loading {
		align-self: stretch;
		height: 1.4cqw;
		margin-top: 3cqw;
		border-radius: 1cqw;
		background: rgb(255 255 255 / 0.16);
		overflow: hidden;
	}

	.loading span {
		display: block;
		height: 100%;
		border-radius: inherit;
		background: var(--mint);
		transform-origin: 0 0;
	}

	.move {
		display: grid;
		grid-template-columns: repeat(2, 18cqw);
		justify-content: space-between;
		width: 100%;
		text-align: center;
	}

	.app {
		position: relative;
		z-index: 1;
	}

	.app span,
	.folder svg {
		display: block;
		width: 14cqw;
		margin: 0 auto 1.4cqw;
	}

	/* The tile needs an edge, since the window has its color. */
	.app span {
		border-radius: 26%;
		outline: 0.5cqw solid var(--mint);
	}

	/* The place in the top bar it lands in. */
	.hero {
		--eye: #fff;
		position: absolute;
		top: 1.2cqh;
		left: 78cqw;
		width: 4.6cqh;
		visibility: hidden;
	}

	img {
		position: absolute;
		top: 7.4cqh;
		left: calc(78cqw + 2.3cqh - 18cqw);
		width: 36cqw;
		height: auto;
		transform-origin: 50% 0;
		visibility: hidden;
	}

	.done .hero,
	.done img {
		visibility: visible;
	}

	@media (prefers-reduced-motion: no-preference) {
		.pointer {
			animation: point 1000ms var(--ease) both;
		}

		.button b {
			animation: press 260ms 1050ms var(--ease);
		}

		.loading span {
			animation: fill 1100ms 1250ms cubic-bezier(0.5, 0, 0.2, 1) both;
		}

		.app {
			animation: carry 900ms 1050ms cubic-bezier(0.5, 0, 0.2, 1) forwards;
		}

		.done .button b {
			animation: none;
		}

		.done .hero {
			animation: leap 1300ms both;
		}

		.done img {
			animation: drop 420ms 1250ms var(--ease) both;
		}
	}

	@keyframes press {
		50% {
			scale: 0.86;
		}
	}

	@keyframes point {
		from {
			translate: 24cqw 30cqh;
		}
	}

	@keyframes fill {
		from {
			scale: 0 1;
		}
	}

	/* Over to the folder, and into it. */
	@keyframes carry {
		80% {
			opacity: 1;
			translate: 37cqw 0;
			scale: 1;
		}

		100% {
			opacity: 0;
			translate: 37cqw 0;
			scale: 0.4;
		}
	}

	/* Out of the window, a squash before the jump, over the top, and into its place.
	   White on the window, dark once it is over the mint. */
	@keyframes leap {
		0% {
			--eye: var(--forest);
			color: #fff;
			translate: -42cqw 70cqh;
			scale: 0;
			animation-timing-function: var(--spring);
		}

		30% {
			--eye: var(--forest);
			color: #fff;
			translate: -42cqw 42cqh;
			scale: 5;
			animation-timing-function: ease-in-out;
		}

		42% {
			--eye: var(--forest);
			color: #fff;
			translate: -42cqw 45cqh;
			scale: 5.8 3.9;
			animation-timing-function: cubic-bezier(0.2, 0.8, 0.4, 1);
		}

		60% {
			--eye: #fff;
			color: var(--forest);
		}

		68% {
			--eye: #fff;
			color: var(--forest);
			translate: -20cqw 14cqh;
			rotate: 200deg;
			scale: 4;
			animation-timing-function: cubic-bezier(0.5, 0, 0.7, 0.6);
		}

		90% {
			translate: 0 0;
			rotate: 360deg;
			scale: 1.5 0.8;
		}

		100% {
			translate: 0 0;
			rotate: 360deg;
			scale: 1;
		}
	}

	@keyframes drop {
		from {
			opacity: 0;
			scale: 0.7;
		}
	}

	@media (max-width: 64rem) {
		.film {
			grid-template-columns: minmax(0, 1fr);
		}

		.stage {
			order: -1;
		}
	}

	@media (max-width: 40rem) {
		.stage {
			aspect-ratio: 1;
		}

		.window {
			inset-inline: 4cqw 12cqw;
		}
	}
</style>
