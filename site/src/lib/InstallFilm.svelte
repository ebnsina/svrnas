<script lang="ts">
	import { onMount } from 'svelte';
	import { asset } from '$app/paths';
	import Character from './Character.svelte';
	import { site } from './content.ts';
	import { still } from './motion.ts';

	const steps = [
		{ title: 'Copy the command', text: 'You need macOS 14 or later, Xcode and the Rex terminal.' },
		{ title: 'Paste it into your terminal', text: 'It builds the app on your own Mac.' },
		{ title: 'Look up', text: 'Your new friend is in the top bar, waiting for its first server.' }
	];
	// The film's scenes. It rests on the last one, which is all there is without motion.
	const COPY = 0;
	const PASTE = 1;
	const BUILD = 2;
	const DONE = 3;
	const stepOf = [0, 1, 1, 2];

	let scene = $state(DONE);
	let typed = $state(site.install.length);
	let stage: HTMLElement;
	let take = 0;

	async function play() {
		const mine = ++take;
		const wait = (ms: number) => new Promise((done) => setTimeout(done, ms));
		scene = COPY;
		typed = 0;
		await wait(1900);
		if (mine !== take) return;
		scene = PASTE;
		await wait(450);
		while (mine === take && typed < site.install.length) {
			typed += 2;
			await wait(28);
		}
		await wait(350);
		if (mine !== take) return;
		scene = BUILD;
		await wait(1700);
		if (mine === take) scene = DONE;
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
				<li class={{ now: stepOf[scene] === index }}>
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

	<div class={['stage', ['copy', 'paste', 'build', 'done'][scene]]} bind:this={stage} aria-hidden="true">
		<div class="bar"><b>Rex</b><span>File</span><span>Edit</span><span>View</span><span class="time">9:41</span></div>
		<div class="terminal">
			<p>~ ❯ {site.install.slice(0, typed)}<i></i></p>
			<p class="building"><span></span></p>
			<p class="built">Build complete!</p>
		</div>
		<div class="pill"><code>git clone https://…</code><b>Copy</b></div>
		<svg class="pointer" viewBox="0 0 24 24"><path d="M4 2 20 12l-7 1.5L9.5 20Z" fill="#fff" stroke="var(--forest)" stroke-width="1.8" stroke-linejoin="round" /></svg>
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

	.terminal {
		position: absolute;
		inset: 38cqh 26cqw 0 5cqw;
		padding: 3.4cqw;
		border-radius: 2cqw 2cqw 0 0;
		background: var(--forest);
		color: #fff;
		font: 400 max(2.1cqw, 0.625rem) / 1.7 var(--code);
		overflow-wrap: anywhere;
	}

	.terminal i {
		display: inline-block;
		width: 0.6em;
		height: 1.15em;
		margin-inline-start: 0.2em;
		background: var(--mint);
		vertical-align: text-bottom;
	}

	.building {
		height: 1.4cqw;
		margin-block: 2.4cqw 1.6cqw;
		border-radius: 1cqw;
		background: rgb(255 255 255 / 0.16);
		overflow: hidden;
	}

	.building span {
		display: block;
		height: 100%;
		border-radius: inherit;
		background: var(--mint);
		transform-origin: 0 0;
	}

	.built {
		color: var(--mint);
	}

	.copy .building,
	.paste .building,
	.stage:not(.done) .built {
		visibility: hidden;
	}

	.pill {
		position: absolute;
		top: 19cqh;
		left: 5cqw;
		display: flex;
		align-items: center;
		gap: 2.4cqw;
		padding: 1.2cqw 1.2cqw 1.2cqw 3cqw;
		border-radius: 10cqw;
		background: #fff;
		font-size: max(2.2cqw, 0.6875rem);
		visibility: hidden;
	}

	.pill b {
		padding: 1cqw 2.6cqw;
		border-radius: 10cqw;
		background: var(--forest);
		color: #fff;
	}

	.pointer {
		position: absolute;
		top: 24cqh;
		left: 42cqw;
		width: 5cqw;
		visibility: hidden;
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
		.copy .pill {
			visibility: visible;
			animation: pop 600ms var(--spring) both;
		}

		.copy .pill b {
			animation: press 260ms 1250ms var(--ease);
		}

		.copy .pointer {
			visibility: visible;
			animation: point 1100ms var(--ease) both;
		}

		.build .building span {
			animation: fill 1600ms cubic-bezier(0.5, 0, 0.2, 1) both;
		}

		.build .terminal {
			animation: rumble 160ms 9 linear;
		}

		.done .hero {
			animation: leap 1300ms both;
		}

		.done img {
			animation: drop 420ms 1250ms var(--ease) both;
		}
	}

	@keyframes pop {
		from {
			scale: 0;
		}
	}

	@keyframes press {
		50% {
			scale: 0.86;
		}
	}

	@keyframes point {
		from {
			translate: 40cqw 50cqh;
		}
	}

	@keyframes fill {
		from {
			scale: 0 1;
		}
	}

	@keyframes rumble {
		25% {
			translate: 0.3cqw 0;
		}

		75% {
			translate: -0.3cqw 0;
		}
	}

	/* Out of the terminal, a squash before the jump, over the top, and into its place.
	   White on the terminal, dark once it is over the mint. */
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

		.terminal {
			inset-inline: 4cqw 12cqw;
		}
	}
</style>
