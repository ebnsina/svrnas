<script lang="ts">
	import { resolve } from '$app/paths';
	import { page } from '$app/state';
	import Logo from '#lib/Logo.svelte';

	const missing = $derived(page.status === 404);
	const title = $derived(missing ? 'This page doesn’t exist' : 'Something went wrong');
</script>

<svelte:head>
	<title>{title} | Svrnas</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<div>
	<span class="face"><Logo /></span>
	<h1>{title}</h1>
	<p>
		{missing
			? 'The link may be old, or the address may have a typo.'
			: 'This page didn’t load. Try again in a moment.'}
	</p>
	<a class="solid" href={resolve('/')}>Go to the home page</a>
</div>

<style>
	div {
		display: grid;
		align-content: center;
		justify-items: center;
		gap: 1rem;
		min-height: calc(100dvh - 10rem);
		padding: 1.5rem;
		text-align: center;
		background: var(--mint);
		color: var(--forest);
	}

	.face {
		width: 7rem;
	}
</style>
