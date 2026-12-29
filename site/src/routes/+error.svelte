<script lang="ts">
	import { resolve } from '$app/paths';
	import { page } from '$app/state';
	import Mascot from '#lib/Mascot.svelte';
	import Button from '#lib/ui/Button.svelte';

	const missing = $derived(page.status === 404);
	const title = $derived(missing ? 'This page doesn’t exist' : 'Something went wrong');
</script>

<svelte:head>
	<title>{title} | Svrnas</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<div>
	<Mascot size={72} />
	<h1>{title}</h1>
	<p>
		{missing
			? 'The link may be old, or the address may have a typo.'
			: 'This page didn’t load. Try again in a moment.'}
	</p>
	<Button href={resolve('/')}>Go to the home page</Button>
</div>

<style>
	div {
		display: grid;
		align-content: center;
		justify-items: center;
		gap: 1rem;
		min-height: 60dvh;
		padding: 1.5rem;
		text-align: center;
	}

	p {
		color: var(--kit-ink-muted);
	}
</style>
