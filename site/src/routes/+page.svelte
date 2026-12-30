<script lang="ts">
	import { FeatherIcon, KeyboardIcon, LaptopIcon } from '@hugeicons/core-free-icons';
	import { HugeiconsIcon } from '@hugeicons/svelte';
	import { features, keys, questions, safety, site, steps } from '#lib/content.ts';
	import InstallCommand from '#lib/InstallCommand.svelte';
	import Mascot from '#lib/Mascot.svelte';
	import Panel from '#lib/Panel.svelte';
	import ServerRow from '#lib/ServerRow.svelte';
	import { servers } from '#lib/session.svelte.ts';
	import Terminal from '#lib/Terminal.svelte';
	import Accordion from '#lib/ui/Accordion.svelte';
	import Button from '#lib/ui/Button.svelte';
	import Wallpaper from '#lib/Wallpaper.svelte';

	const icons: Record<string, typeof KeyboardIcon> = {
		keyboard: KeyboardIcon,
		dock: LaptopIcon,
		feather: FeatherIcon
	};
	// What the terminal looks like after a click, for each of the three steps.
	const pictures = [
		{ tabs: ['Blog'], active: 0, lines: ['~ ❯', 'ubuntu@blog:~$'] },
		{ tabs: ['zsh', 'Blog'], active: 1, lines: ['ubuntu@blog:~$'] },
		{ tabs: ['Blog', 'Database', 'zsh'], active: 0, lines: ['ubuntu@blog:~$ uptime', 'up 41 days', 'ubuntu@blog:~$'] }
	];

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
	<Wallpaper />
	<div class="pitch">
		<h1>Log in to your servers <span>in one click</span></h1>
		<p class="lede">
			Svrnas is a tiny Mac app for the Rex terminal. Save an SSH server once, and it’s a click away
			in your top bar. Go on, pick one.
		</p>
		<Button href="#install">Install Svrnas</Button>
	</div>
	<div class="hang"><Panel /></div>
	<div class="screen"><Terminal /></div>
</section>

<section class="versus" aria-labelledby="versus-title">
	<h2 id="versus-title">You have better things <span>to remember</span></h2>
	<div class="sides">
		<div class="before">
			<h3>Without Svrnas</h3>
			<p class="command">
				<code>ssh -i ~/.ssh/<mark>which_key_was_it</mark> -p <mark>22?</mark> <mark>ubuntu? root?</mark>@<mark>10.0.0.…</mark></code>
			</p>
		</div>
		<div class="after">
			<h3>With Svrnas</h3>
			<div class="one"><ServerRow server={servers[0]} /></div>
		</div>
	</div>
</section>

<section id="how" class="tint" aria-labelledby="how-title">
	<h2 id="how-title">Always in the right place, <span>never in your way</span></h2>
	<p class="lede">Before it logs in, Svrnas looks at your terminal and picks where to go.</p>
	<ol>
		{#each steps as step, index (step.title)}
			<li>
				<div class="mini" aria-hidden="true">
					<div class="mini-tabs">
						{#each pictures[index].tabs as tab, at (tab)}<span class={{ on: at === pictures[index].active }}>{tab}</span>{/each}
					</div>
					{#each pictures[index].lines as line, at (at)}
						<code>{line}{#if at === pictures[index].lines.length - 1}<i></i>{/if}</code>
					{/each}
				</div>
				<h3>{step.title}</h3>
				<p>{step.text}</p>
			</li>
		{/each}
	</ol>
</section>

<section id="features" aria-label="Features">
	<div class="feature">
		<div>
			<h2>{keys.title}</h2>
			<p>{keys.text}</p>
		</div>
		<div class="form" aria-hidden="true">
			<span>Private key</span>
			<div class="field key"><code>-----BEGIN OPENSSH PRIVATE KEY-----</code>{#each [92, 97, 88, 95, 41] as width (width)}<i style:width="{width}%"></i>{/each}<code>-----END OPENSSH PRIVATE KEY-----</code></div>
			<span>Save as, in your .ssh folder</span>
			<div class="field">svrnas_blog</div>
			<b>Save</b>
		</div>
	</div>
	<div class="feature flip">
		<div>
			<h2>{safety.title}</h2>
			<p>{safety.text}</p>
		</div>
		<div class="refused" aria-hidden="true">
			<Mascot body="#ffb4bd" size={132} worried />
			<code><b>REMOTE HOST IDENTIFICATION HAS CHANGED!</b>
Host key verification failed.</code>
		</div>
	</div>
	<ul>
		{#each features as feature (feature.title)}
			<li>
				<HugeiconsIcon icon={icons[feature.icon]} size={26} />
				<h3>{feature.title}</h3>
				<p>{feature.text}</p>
			</li>
		{/each}
	</ul>
</section>

<section id="questions" class="tint" aria-labelledby="questions-title">
	<h2 id="questions-title">Questions <span>people ask</span></h2>
	<Accordion items={questions}>
		{#snippet panel(item)}{item.text}{/snippet}
	</Accordion>
</section>

<section id="install" class="closing" aria-labelledby="install-title">
	<Wallpaper />
	<h2 id="install-title">Give your servers <span>a home in the top bar</span></h2>
	<p class="lede">
		Free, with its code on GitHub. You need macOS 14 or later, Xcode and <a href={site.rex}>Rex</a>. Paste
		this into your terminal and it builds, installs and opens the app.
	</p>
	<InstallCommand />
	<div class="family" aria-hidden="true">
		{#each [96, 132, 176, 120, 88] as size, index (index)}
			<Mascot {size} body={['#a9d8ff', '#d3bcff', '#ccd9f7', '#ffc3da', '#ffd2a8'][index]} />
		{/each}
	</div>
</section>

<style>
	section {
		position: relative;
		padding: clamp(4.5rem, 9vw, 8rem) max(1.5rem, (100% - 72rem) / 2);
	}

	.tint {
		background: var(--tint);
	}

	.lede {
		max-width: 46ch;
		font-size: 1.125rem;
	}

	/* The hero sits under the header, so the wallpaper reaches the top of the page. */
	.hero,
	.closing {
		isolation: isolate;
		overflow: hidden;
		background: linear-gradient(
			light-dark(#cfe0ff, #0b0e2a),
			light-dark(#f3f0ff, #1b1f52) 75%
		);
		color: light-dark(#16182b, #f4f4ff);
	}

	.hero {
		display: grid;
		grid-template-columns: minmax(0, 1fr) 22rem;
		column-gap: 4rem;
		margin-top: -3rem;
		padding-block: 3.625rem 0;
	}

	.pitch {
		display: grid;
		align-content: center;
		justify-items: start;
		gap: 1.5rem;
		padding-block: 3rem;
	}

	h1 {
		max-width: 11ch;
	}

	.hero h1 {
		font-size: clamp(38px, 5.4vw, 72px);
	}

	.screen {
		grid-column: 1 / -1;
		margin-top: 2.5rem;
	}

	.versus {
		display: grid;
		gap: 3.5rem;
	}

	.versus h2,
	#how h2,
	.closing h2 {
		font-size: clamp(28px, 3.6vw, 44px);
		letter-spacing: -0.034em;
	}

	.sides {
		display: grid;
		grid-template-columns: minmax(0, 1.5fr) minmax(0, 1fr);
		gap: 4rem;
	}

	.before h3,
	.after h3 {
		color: var(--kit-ink-muted);
		font-size: 0.9375rem;
		font-weight: 500;
		letter-spacing: 0;
	}

	.command {
		margin-top: 1rem;
	}

	.command code {
		font-size: clamp(1.125rem, 2.1vw, 1.625rem);
		line-height: 1.7;
		overflow-wrap: anywhere;
	}

	mark {
		background: none;
		color: var(--kit-danger);
		text-decoration: underline wavy 1.5px;
		text-underline-offset: 0.3em;
	}

	.one {
		margin-top: 1rem;
		padding: 0.75rem;
		border-radius: 14px;
		background: var(--kit-surface);
		box-shadow: var(--kit-shadow);
	}

	#how .lede {
		max-width: 62ch;
		margin-top: 1rem;
		color: var(--kit-ink-muted);
	}

	ol,
	ul {
		display: grid;
		grid-template-columns: repeat(3, minmax(0, 1fr));
		gap: 2.5rem;
		margin: 3.5rem 0 0;
		padding: 0;
		list-style: none;
	}

	li h3 {
		margin-top: 1.25rem;
	}

	li p {
		margin-top: 0.375rem;
		color: var(--kit-ink-muted);
	}

	.mini,
	.refused {
		background: #131417;
		box-shadow: 0 0 0 1px light-dark(transparent, #34343a);
		color: #e9eaee;
	}

	.mini {
		display: grid;
		align-content: start;
		height: 11rem;
		border-radius: 12px;
		overflow: hidden;
	}

	.mini-tabs {
		display: flex;
		gap: 0.25rem;
		margin-bottom: 0.625rem;
		padding: 0.5rem;
		background: #1c1d22;
		font-size: 0.8125rem;
	}

	.mini-tabs span {
		padding: 0.25rem 0.75rem;
		border-radius: 6px;
		color: #a9acb8;
	}

	.mini-tabs .on {
		background: #33353e;
		color: #fff;
	}

	.mini code {
		padding-inline: 1.125rem;
		font-size: 0.8125rem;
		line-height: 1.8;
	}

	.mini i {
		display: inline-block;
		width: 0.45rem;
		height: 0.95rem;
		margin-inline-start: 0.5rem;
		background: #8fd6a4;
		vertical-align: text-bottom;
	}

	#features {
		display: grid;
		gap: clamp(4.5rem, 9vw, 7.5rem);
	}

	#features ul {
		margin: 0;
	}

	.feature {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		align-items: center;
		gap: 5rem;
	}

	.feature h2 {
		font-size: clamp(26px, 3vw, 36px);
	}

	.feature p {
		max-width: 46ch;
		margin-top: 1rem;
		color: var(--kit-ink-muted);
		font-size: 1.0625rem;
	}

	.flip > :first-child {
		order: 1;
	}

	.form {
		display: grid;
		gap: 0.375rem;
		padding: 1.5rem;
		border-radius: 18px;
		background: var(--tint);
		color: var(--kit-ink-muted);
		font-size: 0.875rem;
	}

	.field {
		margin-bottom: 0.625rem;
		padding: 0.625rem 0.75rem;
		border-radius: 8px;
		background: light-dark(#fff, #303035);
		color: var(--kit-ink);
	}

	.key {
		display: grid;
		gap: 0.5rem;
		overflow: hidden;
		white-space: nowrap;
	}

	.key i {
		height: 0.5rem;
		border-radius: 4px;
		background: light-dark(#f0f0f0, #4a4a51);
	}

	.form b {
		justify-self: end;
		padding: 0.375rem 1.125rem;
		border-radius: 8px;
		background: #5d58e6;
		color: #fff;
		font-weight: 600;
	}

	.refused {
		display: grid;
		justify-items: center;
		gap: 1.75rem;
		padding: 2.5rem 1.5rem;
		border-radius: 18px;
	}

	.refused code {
		font-size: 0.8125rem;
		line-height: 1.8;
		text-align: center;
		white-space: pre-line;
	}

	.refused b {
		display: block;
		color: #ff9ead;
		font-weight: 500;
	}

	#questions {
		display: grid;
		grid-template-columns: minmax(0, 1fr) minmax(0, 2fr);
		gap: 2.5rem 4rem;
		align-items: start;
	}

	#questions h2 {
		font-size: clamp(26px, 3vw, 36px);
	}

	.closing {
		display: grid;
		grid-template-columns: minmax(0, 1fr);
		justify-items: center;
		gap: 1.5rem;
		padding-bottom: 0;
		text-align: center;
	}

	.closing .lede {
		max-width: 56ch;
	}

	.closing a {
		color: inherit;
		text-underline-offset: 0.2em;
	}

	.family {
		display: flex;
		align-items: end;
		justify-content: center;
		gap: clamp(0.75rem, 3vw, 2.5rem);
		width: 100%;
		margin-top: 3.5rem;
		padding-bottom: 2.5rem;
	}

	.family :global(svg) {
		min-width: 0;
		height: auto;
	}

	@media (max-width: 56rem) {
		.hero {
			grid-template-columns: minmax(0, 1fr);
		}

		.pitch {
			padding-block: 2.5rem 2rem;
		}

		.screen {
			margin-top: 1.25rem;
		}

		.sides,
		.feature,
		#questions,
		ol,
		ul {
			grid-template-columns: minmax(0, 1fr);
			gap: 2.5rem;
		}

		.flip > :first-child {
			order: 0;
		}
	}
</style>
