<script lang="ts">
	import {
		Key01Icon,
		KeyboardIcon,
		LaptopIcon,
		LockPasswordIcon,
		SecurityCheckIcon,
		FeatherIcon
	} from '@hugeicons/core-free-icons';
	import { HugeiconsIcon } from '@hugeicons/svelte';
	import { features, questions, site, steps } from '#lib/content.ts';
	import Demo from '#lib/Demo.svelte';
	import InstallCommand from '#lib/InstallCommand.svelte';
	import Mascot from '#lib/Mascot.svelte';
	import Accordion from '#lib/ui/Accordion.svelte';
	import Button from '#lib/ui/Button.svelte';

	const icons: Record<string, typeof Key01Icon> = {
		keychain: LockPasswordIcon,
		key: Key01Icon,
		shield: SecurityCheckIcon,
		keyboard: KeyboardIcon,
		dock: LaptopIcon,
		feather: FeatherIcon
	};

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
	<Mascot size={88} />
	<h1>Log in to your servers <span>in one click</span></h1>
	<p class="lede">
		Svrnas is a tiny Mac app for the Rex terminal. Save an SSH server once, then click it in the top
		bar. No command to remember, no password to paste.
	</p>
	<Button href="#install">Install Svrnas</Button>
	<Demo />
</section>

<section id="how" class="tint" aria-labelledby="how-title">
	<h2 id="how-title">Set up once, <span>then just click</span></h2>
	<ol>
		{#each steps as step, index (step.title)}
			<li>
				<span class="number" aria-hidden="true">{index + 1}</span>
				<h3>{step.title}</h3>
				<p>{step.text}</p>
			</li>
		{/each}
	</ol>
</section>

<section id="features" aria-labelledby="features-title">
	<h2 id="features-title">Small on purpose, <span>careful where it counts</span></h2>
	<ul>
		{#each features as feature (feature.title)}
			<li>
				<HugeiconsIcon icon={icons[feature.icon]} size={24} />
				<h3>{feature.title}</h3>
				<p>{feature.text}</p>
			</li>
		{/each}
	</ul>
</section>

<section id="questions" class="tint" aria-labelledby="questions-title">
	<h2 id="questions-title">Questions people ask</h2>
	<div class="answers">
		<Accordion items={questions}>
			{#snippet panel(item)}{item.text}{/snippet}
		</Accordion>
	</div>
</section>

<section id="install" class="closing" aria-labelledby="install-title">
	<h2 id="install-title">Install it <span>with one command</span></h2>
	<p class="lede">
		You need macOS 14 or later, Xcode and <a href={site.rex}>Rex</a>. Paste this into your terminal:
		it builds the app, puts it in Applications and opens it.
	</p>
	<InstallCommand />
</section>

<style>
	section {
		padding: clamp(4rem, 8vw, 6.5rem) max(1.5rem, (100% - 72rem) / 2);
		scroll-margin-top: 0;
	}

	.tint {
		background: var(--tint);
	}

	h2 {
		text-align: center;
	}

	.hero,
	.closing {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		justify-items: center;
		gap: 1.5rem;
		text-align: center;
	}

	.hero {
		padding-top: clamp(1.5rem, 4vw, 3rem);
	}

	.hero > :global(.demo) {
		margin-top: 1.5rem;
	}

	h1 {
		max-width: 13ch;
	}

	.lede {
		max-width: 56ch;
		color: var(--kit-ink-muted);
		font-size: 1.0625rem;
	}

	.lede a {
		color: var(--kit-ink);
		text-underline-offset: 0.2em;
	}

	ol,
	ul {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
		gap: 3rem;
		margin: 3rem 0 0;
		padding: 0;
		list-style: none;
	}

	li p {
		margin-top: 0.375rem;
		color: var(--kit-ink-muted);
	}

	li h3 {
		margin-top: 1rem;
	}

	.number {
		display: grid;
		place-items: center;
		width: 2.25rem;
		height: 2.25rem;
		background: var(--kit-ink);
		color: var(--kit-on-ink);
		font-weight: 700;
	}

	.answers {
		max-width: 46rem;
		margin: 2rem auto 0;
	}

	@media (max-width: 60rem) {
		ul {
			grid-template-columns: repeat(2, minmax(0, 1fr));
		}
	}

	@media (max-width: 48rem) {
		ol {
			grid-template-columns: minmax(0, 1fr);
			gap: 2rem;
		}
	}

	@media (max-width: 36rem) {
		ul {
			grid-template-columns: minmax(0, 1fr);
			gap: 2rem;
		}
	}
</style>
