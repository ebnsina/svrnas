<script lang="ts">
	import '../app.css';
	import font from '@fontsource-variable/figtree/files/figtree-latin-wght-normal.woff2?url';
	import { asset, resolve } from '$app/paths';
	import { site } from '#lib/content.ts';
	import Mascot from '#lib/Mascot.svelte';
	import ThemeSwitch from '#lib/ThemeSwitch.svelte';
	import Button from '#lib/ui/Button.svelte';
	import type { LayoutProps } from './$types';

	let { children }: LayoutProps = $props();
	const home = resolve('/');

	// Tells the browser tests that the page answers to input.
	$effect(() => {
		document.documentElement.dataset.ready = '';
	});
</script>

<svelte:head>
	<link rel="icon" type="image/png" href={asset('icon.png')} />
	<link rel="apple-touch-icon" href={asset('icon.png')} />
	<link rel="preload" href={font} as="font" type="font/woff2" crossorigin="anonymous" />
</svelte:head>

<a class="skip" href="#content">Skip to content</a>

<header>
	<a class="brand" href={home}><Mascot size={28} />{site.name}</a>
	<nav aria-label="Main">
		<a href="{home}#how">How it works</a>
		<a href="{home}#features">Features</a>
		<a href="{home}#questions">Questions</a>
	</nav>
	<div class="action"><Button variant="outline" href={site.repository}>GitHub</Button></div>
</header>

<main id="content" tabindex="-1">{@render children()}</main>

<footer>
	<div class="about">
		<a class="brand" href={home}><Mascot size={28} />{site.name}</a>
		<p>Your servers, one click away.</p>
		<ThemeSwitch />
	</div>
	<nav aria-label="Footer">
		<div>
			<h2>Svrnas</h2>
			<ul>
				<li><a href="{home}#how">How it works</a></li>
				<li><a href="{home}#features">Features</a></li>
				<li><a href="{home}#questions">Questions</a></li>
				<li><a href="{home}#install">Install</a></li>
			</ul>
		</div>
		<div>
			<h2>More</h2>
			<ul>
				<li><a href={site.repository}>Source code</a></li>
				<li><a href="{site.repository}/blob/main/CHANGELOG.md">What’s new</a></li>
				<li><a href="{site.repository}/issues">Report a problem</a></li>
				<li><a href={resolve('/llms.txt')} data-sveltekit-reload>llms.txt</a></li>
			</ul>
		</div>
	</nav>
	<p class="credit">Built by <a href={site.author.url}>{site.author.name}</a></p>
</footer>

<style>
	main {
		outline: none;
	}

	a {
		color: inherit;
		text-decoration: none;
	}

	.skip {
		position: fixed;
		top: 0.5rem;
		left: 0.5rem;
		z-index: 10;
		padding: 0.5rem 1rem;
		background: var(--kit-accent);
		color: var(--kit-on-accent);
	}

	.skip:not(:focus) {
		clip-path: inset(50%);
	}

	header {
		display: grid;
		grid-template-columns: 1fr auto 1fr;
		align-items: center;
		gap: 1rem;
		max-width: 72rem;
		margin: 0 auto;
		padding: 1rem 1.5rem;
	}

	.brand {
		display: inline-flex;
		align-items: center;
		justify-self: start;
		gap: 0.625rem;
		min-height: 2.75rem;
		font-size: 1.1875rem;
		font-weight: 700;
		letter-spacing: -0.022em;
	}

	header nav {
		display: flex;
		gap: 2rem;
		font-size: 0.9375rem;
	}

	header nav a,
	li a {
		color: var(--kit-ink-muted);
	}

	.action {
		justify-self: end;
	}

	footer {
		display: grid;
		grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
		gap: 3rem;
		padding: 4rem max(1.5rem, (100% - 72rem) / 2) 3rem;
		font-size: 0.9375rem;
	}

	.about {
		display: grid;
		justify-items: start;
		align-content: start;
		gap: 0.75rem;
	}

	.about p,
	.credit {
		color: var(--kit-ink-muted);
	}

	footer nav {
		display: grid;
		grid-template-columns: repeat(2, minmax(0, 1fr));
		gap: 2rem;
	}

	h2 {
		margin-bottom: 0.5rem;
		font-size: 0.875rem;
		font-weight: 600;
		letter-spacing: 0;
	}

	ul {
		margin: 0;
		padding: 0;
		list-style: none;
	}

	li a {
		display: block;
		padding-block: 0.3125rem;
	}

	.credit {
		grid-column: 1 / -1;
		text-align: center;
	}

	.credit a {
		color: var(--kit-ink);
		font-weight: 600;
	}

	@media (hover: hover) and (pointer: fine) {
		header nav a:hover,
		li a:hover {
			color: var(--kit-ink);
		}

		.credit a:hover {
			text-decoration: underline;
			text-underline-offset: 0.25em;
		}
	}

	@media (pointer: coarse) {
		li a {
			padding-block: 0.625rem;
		}
	}

	@media (max-width: 48rem) {
		header {
			grid-template-columns: 1fr auto;
		}

		header nav {
			display: none;
		}

		footer {
			grid-template-columns: minmax(0, 1fr);
		}
	}
</style>
