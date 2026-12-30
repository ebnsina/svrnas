<script lang="ts">
	import '../app.css';
	import font from '@fontsource/anton/files/anton-latin-400-normal.woff2?url';
	import { asset, resolve } from '$app/paths';
	import Logo from '#lib/Logo.svelte';
	import { site } from '#lib/content.ts';
	import ThemeButton from '#lib/ThemeButton.svelte';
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
	<a class="brand" href={home}><span><Logo /></span>{site.name}</a>
	<nav aria-label="Main">
		<a href={site.repository}>GitHub</a>
		<a href="{home}#install">Install</a>
		<ThemeButton />
	</nav>
</header>

<main id="content" tabindex="-1">{@render children()}</main>

<footer>
	<p>Built by <a href={site.author.url}>{site.author.name}</a></p>
	<nav aria-label="Footer">
		<a href={site.repository}>Source code</a>
		<a href="{site.repository}/blob/main/CHANGELOG.md">What’s new</a>
		<a href="{site.repository}/issues">Report a problem</a>
		<a href={resolve('/llms.txt')} data-sveltekit-reload>llms.txt</a>
	</nav>
</footer>

<style>
	main {
		outline: none;
	}

	.skip {
		position: fixed;
		top: 0.5rem;
		left: 0.5rem;
		z-index: 10;
		padding: 0.5rem 1rem;
		background: var(--plum);
		color: #fff;
	}

	.skip:not(:focus) {
		clip-path: inset(50%);
	}

	header,
	footer {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		justify-content: space-between;
		gap: 0 2rem;
		padding-inline: var(--side);
	}

	header {
		min-height: 4.5rem;
	}

	nav {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0 1.75rem;
		font-weight: 500;
	}

	nav a,
	.brand,
	footer p a {
		display: inline-flex;
		align-items: center;
		min-height: 2.75rem;
		text-decoration: none;
	}

	.brand {
		gap: 0.625rem;
		font: 400 1.625rem/1 var(--display);
	}

	.brand span {
		width: 2.25rem;
	}

	/* The last block, which the little server stands behind. */
	footer {
		position: relative;
		padding-block: 1.5rem;
		background: var(--plum);
		color: #fff;
	}

	footer p a {
		font-weight: 600;
	}

	@media (hover: hover) and (pointer: fine) {
		nav a:hover,
		footer p a:hover {
			text-decoration: underline;
		}
	}

	@media (max-width: 30rem) {
		header {
			column-gap: 0.5rem;
		}

		header nav {
			gap: 0 clamp(0.375rem, 10vw - 1.5rem, 1.125rem);
		}
	}
</style>
