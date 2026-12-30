<script lang="ts">
	import { asset } from '$app/paths';
	import { facts, questions, site } from '#lib/content.ts';
	import ByHand from '#lib/ByHand.svelte';
	import Character from '#lib/Character.svelte';
	import InstallCommand from '#lib/InstallCommand.svelte';
	import InstallFilm from '#lib/InstallFilm.svelte';
	import { reveal } from '#lib/motion.ts';
	import Servers from '#lib/Servers.svelte';

	// Real screenshots of the app, with made-up servers.
	const shots = [
		{ light: 'list-light.png', dark: 'list-dark.png', alt: 'The Svrnas panel, listing four servers under a search field', height: 664 },
		{ light: 'form-light.png', dark: 'form-dark.png', alt: 'The form for a new server: address, name, username, and a password or SSH key', height: 714 }
	] as const;

	const data = [
		{
			'@context': 'https://schema.org',
			'@type': 'SoftwareApplication',
			name: site.name,
			description: site.description,
			url: site.url,
			image: `${site.url}og.png`,
			applicationCategory: 'DeveloperApplication',
			operatingSystem: 'macOS 14 or later',
			offers: { '@type': 'Offer', price: '0', priceCurrency: 'USD' },
			author: { '@type': 'Person', name: site.author.name, url: site.author.url }
		},
		{
			'@context': 'https://schema.org',
			'@type': 'FAQPage',
			mainEntity: questions.map(({ title, text }) => ({
				'@type': 'Question',
				name: title,
				acceptedAnswer: { '@type': 'Answer', text }
			}))
		}
	];
	// Escaped, so no text in it can close the script element.
	const ld = `<script type="application/ld+json">${JSON.stringify(data).replace(/</g, '\\u003c')}</${'script'}>`;
</script>

<svelte:head>
	<title>{site.title}</title>
	<meta name="description" content={site.description} />
	<link rel="canonical" href={site.url} />
	<meta property="og:type" content="website" />
	<meta property="og:site_name" content={site.name} />
	<meta property="og:title" content={site.title} />
	<meta property="og:description" content={site.description} />
	<meta property="og:url" content={site.url} />
	<meta property="og:image" content="{site.url}og.png" />
	<meta property="og:image:alt" content="The Svrnas mascot, a little two-layer server with two eyes" />
	<meta name="twitter:card" content="summary_large_image" />
	{@html ld}
</svelte:head>

<section class="hero">
	<div class="opening">
		<h1><span>Click a server.</span> <span>You’re logged in.</span></h1>
		<div class="pitch">
			<p>
				Svrnas keeps your SSH servers in the Mac top bar and opens them in the Rex terminal. Try it
				right here.
			</p>
			<p class="start"><a class="solid" href="#install">Install Svrnas</a> Free, for macOS 14 or later</p>
		</div>
	</div>
	<Servers />
</section>

<ByHand />

<section class="app" aria-labelledby="app-title">
	<div {@attach reveal}>
		<h2 id="app-title">This is the whole app</h2>
		<p>One list, and one form to add to it. Type a few letters, press Enter, and you’re in.</p>
	</div>
	{#each shots as { light, dark, alt, height } (alt)}
		<img class="light" src={asset(light)} {alt} width="692" {height} loading="lazy" />
		<img class="dark" src={asset(dark)} {alt} width="692" {height} loading="lazy" />
	{/each}
</section>

<section id="facts" class="facts" aria-label="What it does">
	{#each facts as { title, lead, text } (title)}
		<div {@attach reveal}>
			<h2>{title}</h2>
			<div>
				<p class="lead">{lead}</p>
				<p>{text}</p>
			</div>
		</div>
	{/each}
</section>

<section id="install" class="how" aria-labelledby="how-title">
	<h2 id="how-title" {@attach reveal}>Installed in three steps</h2>
	<InstallFilm />
</section>

<section id="questions" class="questions" aria-labelledby="questions-title">
	<h2 id="questions-title">Questions</h2>
	<dl>
		{#each questions as { title, text }, index (title)}
			<div style:--turn={index % 2} {@attach reveal}>
				<dt>{title}</dt>
				<dd>{text}</dd>
			</div>
		{/each}
	</dl>
</section>

<section class="closing" aria-labelledby="closing-title">
	<h2 id="closing-title" {@attach reveal}>Put it in your top bar</h2>
	<p {@attach reveal}>
		It’s free. Copy this into your terminal. You need macOS 14 or later, Xcode and
		<a href={site.rex}>Rex</a>.
	</p>
	<InstallCommand />
	<div class="mascot" {@attach reveal}><div class="pop"><Character /></div></div>
</section>

<style>
	section {
		padding: clamp(4.5rem, 9vw, 9rem) var(--side);
	}

	.hero {
		display: flex;
		flex-direction: column;
		min-height: calc(100svh - 4.5rem);
		padding: 0;
	}

	.opening {
		display: flex;
		flex-wrap: wrap;
		align-items: end;
		justify-content: space-between;
		gap: 1.25rem 2.5rem;
		padding: 0.25rem var(--side) 2rem;
	}

	/* As large as fits beside the pitch, with the list still on the first screen. */
	h1 {
		font-size: max(min(12.3vw, 3.5rem), min(9vw, 17svh, 13rem));
	}

	h1 span {
		display: block;
		white-space: nowrap;
	}

	.pitch {
		flex: 1 1 18rem;
		max-width: 27rem;
		font-size: 1.125rem;
	}

	.start {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.75rem 1rem;
		margin-top: 1.125rem;
		font-size: 1rem;
	}

	.start a {
		background: light-dark(var(--plum), var(--yellow));
		color: light-dark(#fff, var(--plum));
	}

	.app h2,
	.how h2,
	.questions h2 {
		font-size: clamp(2.25rem, 4.6vw, 4.75rem);
	}

	.app {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto auto;
		align-items: center;
		gap: 2.5rem;
		/* The screenshots tilt past the edge as they swing in. */
		overflow-x: clip;
		background: var(--pink);
		color: var(--plum);
	}

	.app p {
		max-width: 30ch;
		margin-top: 1rem;
		font-size: 1.1875rem;
	}

	img {
		width: clamp(17rem, 27vw, 26rem);
		height: auto;
	}

	.facts {
		display: grid;
		gap: clamp(3rem, 5vw, 5rem);
	}

	.facts > div,
	.questions {
		display: grid;
		grid-template-columns: minmax(0, 1fr) minmax(0, 3fr);
		align-items: start;
		gap: 1rem 3rem;
	}

	.facts h2 {
		padding-top: 0.625rem;
		color: var(--quiet);
		font: 600 1.125rem/1.2 var(--text);
		letter-spacing: 0;
	}

	.facts p {
		max-width: 46ch;
		font-size: 1.25rem;
	}

	.facts .lead {
		max-width: 22em;
		margin-bottom: 0.625rem;
		font: 400 clamp(1.75rem, 3.6vw, 3.75rem) / 1.12 var(--display);
		text-wrap: balance;
	}

	.how {
		display: grid;
		gap: 2.5rem;
		background: var(--sky);
		color: var(--plum);
	}

	dl {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 2.5rem 3rem;
		margin: 0;
	}

	dt {
		font: 400 1.4375rem/1.25 var(--display);
	}

	dd {
		max-width: 52ch;
		margin: 0.5rem 0 0;
		color: var(--quiet);
	}

	.closing {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		justify-items: start;
		gap: 1.5rem;
		overflow: hidden;
		padding-bottom: 0;
		background: var(--yellow);
		color: var(--plum);
	}

	.closing h2 {
		font-size: clamp(3.25rem, 9.6vw, 11rem);
	}

	.closing p {
		max-width: 54ch;
		font-size: 1.125rem;
	}

	/* It stands behind the footer, so only its upper half shows. */
	.mascot {
		justify-self: end;
		width: clamp(14rem, 34vw, 38rem);
		margin-bottom: -9%;
	}

	.pop {
		transform-origin: 50% 100%;
	}

	.mascot :global(.character) {
		transition: translate 500ms var(--spring);
	}

	@media (hover: hover) and (pointer: fine) and (prefers-reduced-motion: no-preference) {
		.mascot:hover :global(.character) {
			translate: 0 -12%;
		}
	}

	@media (prefers-reduced-motion: no-preference) {
		h1 span {
			animation: lift 900ms var(--ease) both;
		}

		h1 span + span {
			animation-delay: 110ms;
		}

		.pitch {
			animation: arrive 900ms 260ms var(--ease) both;
		}

		/* The screenshots swing up into place as they are scrolled to. */
		@supports (animation-timeline: view()) {
			img {
				animation: swing linear both;
				animation-timeline: view();
				animation-range: entry 0% cover 45%;
			}

			img:nth-of-type(n + 3) {
				--from: -10deg;
				--far: 22rem;
			}
		}
	}

	/* Each line comes up from behind its own bottom edge. */
	@keyframes lift {
		from {
			clip-path: inset(0 0 100%);
			translate: 0 100%;
		}

		to {
			clip-path: inset(-10% 0 -20%);
		}
	}

	@keyframes arrive {
		from {
			opacity: 0;
			translate: 0 2.5rem;
		}
	}

	@keyframes swing {
		from {
			translate: 0 var(--far, 12rem);
			rotate: var(--from, 8deg);
		}
	}

	@media (max-width: 64rem) {
		.app {
			grid-template-columns: minmax(0, 1fr);
			justify-items: center;
		}

		.app div {
			justify-self: start;
		}

		img {
			width: min(100%, 22rem);
		}
	}

	@media (max-width: 48rem) {
		.facts > div,
		.questions,
		dl {
			grid-template-columns: minmax(0, 1fr);
		}
	}
</style>
