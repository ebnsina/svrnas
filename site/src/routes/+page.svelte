<script lang="ts">
	import { asset } from '$app/paths';
	import { facts, questions, site } from '#lib/content.ts';
	import Face from '#lib/Face.svelte';
	import InstallCommand from '#lib/InstallCommand.svelte';
	import Servers from '#lib/Servers.svelte';

	// In pieces, so a line never breaks inside one.
	const command = ['ssh', '-i ~/.ssh/blog_ed25519', '-p 2222', 'ubuntu@blog.example.com'];
	const tiles = ['yellow', 'coral', 'sky', 'green', 'pink'];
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
	<meta property="og:image:alt" content="The Svrnas mascot, a smiling little server" />
	<meta name="twitter:card" content="summary_large_image" />
	{@html ld}
</svelte:head>

<section class="hero">
	<h1>Click a server. <span>You’re logged in.</span></h1>
	<p>
		Svrnas is a tiny Mac app that keeps your SSH servers in the top bar and opens them in the Rex
		terminal. This is how it feels.
	</p>
	<Servers />
</section>

<section class="hand" aria-labelledby="hand-title">
	<h2 id="hand-title">The same login, by hand</h2>
	<p class="command"><code>{#each command as part (part)}<span>{part}</span>{' '}{/each}</code></p>
	<p class="count">{command.join(' ').length} characters, <span>if you remember them all.</span></p>
</section>

<section class="app" aria-labelledby="app-title">
	<div>
		<h2 id="app-title">This is the whole app</h2>
		<p>One list, and one form to add to it. Type a few letters, press Enter, and you’re in.</p>
	</div>
	{#each shots as { light, dark, alt, height } (alt)}
		<img class="light" src={asset(light)} {alt} width="692" {height} loading="lazy" />
		<img class="dark" src={asset(dark)} {alt} width="692" {height} loading="lazy" />
	{/each}
</section>

<section id="facts" class="facts" aria-label="What it does">
	{#each facts as { title, lead, text }, index (title)}
		<div style:--tile="var(--{tiles[index]})">
			<h2>{title}</h2>
			<p><strong>{lead}</strong> {text}</p>
		</div>
	{/each}
</section>

<section id="questions" class="questions" aria-labelledby="questions-title">
	<h2 id="questions-title">Questions</h2>
	<dl>
		{#each questions as { title, text } (title)}
			<div>
				<dt>{title}</dt>
				<dd>{text}</dd>
			</div>
		{/each}
	</dl>
</section>

<section id="install" class="install" aria-labelledby="install-title">
	<h2 id="install-title">Put it in your top bar</h2>
	<p>
		Free. You need macOS 14 or later, Xcode and <a href={site.rex}>Rex</a>. Paste this into your
		terminal, and it builds, installs and opens the app.
	</p>
	<InstallCommand />
	<div class="face"><Face /></div>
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

	.hero h1,
	.hero > p {
		margin-inline: var(--side);
	}

	.hero h1 {
		margin-top: 1rem;
		font-size: clamp(2.5rem, 5vw, 4.75rem);
	}

	h1 span {
		font-weight: 400;
	}

	.hero > p {
		max-width: 56ch;
		margin-block: 0.875rem 2rem;
		font-size: 1.125rem;
	}

	.hand {
		background: light-dark(var(--plum), #2b2140);
		color: #fff;
	}

	.hand h2,
	.app h2,
	.questions h2 {
		font-size: clamp(2rem, 3.6vw, 3.5rem);
	}

	.command {
		margin-block: 2.5rem;
		color: var(--yellow);
	}

	.command code {
		font-size: clamp(1.625rem, 5.6vw, 6rem);
		letter-spacing: -0.06em;
		line-height: 1.12;
	}

	.command span {
		display: inline-block;
	}

	.count {
		font: 700 clamp(1.5rem, 2.8vw, 2.75rem) / 1.15 var(--display);
		letter-spacing: -0.02em;
	}

	.count span {
		font-weight: 400;
	}

	.app {
		display: grid;
		grid-template-columns: minmax(0, 1fr) auto auto;
		align-items: center;
		gap: 2.5rem;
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

	/* Each label is a server's tile, in the colors of the list. */
	.facts h2 {
		justify-self: start;
		margin-top: 0.375rem;
		padding: 0.5rem 1rem 0.5625rem;
		border-radius: 999px;
		background: var(--tile);
		color: var(--plum);
		font-size: 1.125rem;
		letter-spacing: -0.01em;
	}

	.facts p {
		max-width: 28em;
		font: 400 clamp(1.625rem, 3vw, 3.25rem) / 1.14 var(--display);
		letter-spacing: -0.025em;
	}

	.facts strong {
		font-weight: 700;
	}

	.questions {
		padding-top: 0;
	}

	dl {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 2.5rem 3rem;
		margin: 0;
	}

	dt {
		font: 700 1.3125rem/1.25 var(--display);
		letter-spacing: -0.01em;
	}

	dd {
		max-width: 52ch;
		margin: 0.5rem 0 0;
		color: var(--quiet);
	}

	.install {
		--eyes: var(--yellow);
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		justify-items: start;
		gap: 1.5rem;
		padding-bottom: 0;
		background: var(--yellow);
		color: var(--plum);
	}

	.install h2 {
		font-size: clamp(3.25rem, 9.8vw, 11rem);
		font-weight: 800;
		letter-spacing: -0.045em;
	}

	.install p {
		max-width: 54ch;
		font-size: 1.125rem;
	}

	.face {
		justify-self: end;
		width: clamp(13rem, 34vw, 36rem);
		margin-top: 1.5rem;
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
