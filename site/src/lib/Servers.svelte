<script lang="ts">
	import { onMount, tick } from 'svelte';
	import Character from './Character.svelte';
	import { still } from './motion.ts';

	/** The demo: a list of servers the size of the screen. A click logs in to one, as the app does. */
	const servers = [
		{ name: 'Blog', user: 'ubuntu', address: 'blog.example.com' },
		{ name: 'Database', user: 'admin', address: '10.0.0.12' },
		{ name: 'Media', user: 'ubuntu', address: 'media.example.com' },
		{ name: 'Staging', user: 'deploy', address: 'staging.example.com' }
	];
	let selected = $state(0);
	let open = $state(false);
	let list: HTMLElement;
	let terminal: HTMLElement;
	const server = $derived(servers[selected]);

	// Once, after the opening, the mascot hops down the list and back, to show that the rows answer.
	let tour: ReturnType<typeof setInterval> | undefined;

	onMount(() => {
		if (still()) return;
		const start = setTimeout(() => {
			tour = setInterval(() => {
				selected = (selected + 1) % servers.length;
				if (!selected) clearInterval(tour);
			}, 620);
		}, 1500);
		const stop = () => (clearTimeout(start), clearInterval(tour));
		// Anything the visitor does with the list ends it.
		for (const event of ['pointerover', 'focusin']) list.addEventListener(event, stop);
		return stop;
	});

	async function logIn(index: number) {
		selected = index;
		open = true;
		await tick();
		terminal.querySelector('button')?.focus({ preventScroll: true });
	}

	async function logOut() {
		open = false;
		await tick();
		focusRow(selected);
	}

	function focusRow(index: number) {
		list.querySelectorAll('button')[index]?.focus({ preventScroll: true });
	}

	function onkeydown(event: KeyboardEvent) {
		const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
		if (!step) return;
		event.preventDefault();
		focusRow(Math.max(0, Math.min(selected + step, servers.length - 1)));
	}
</script>

<div class="stage" style:--row={selected} style:--rows={servers.length}>
	<!-- svelte-ignore a11y_no_noninteractive_element_interactions -->
	<ul aria-label="Servers" inert={open} bind:this={list} {onkeydown}>
		{#each servers as { name, user, address }, index (name)}
			<li style:--turn={index}>
				<button
					class={{ selected: index === selected }}
					onpointerenter={() => (selected = index)}
					onfocus={() => (selected = index)}
					onclick={() => logIn(index)}
				>
					<span class="name">{name}</span>
					<span class="face"><Character /></span>
					<span class="address">{user}@{address}</span>
					<span class="login" aria-hidden="true">Log in</span>
				</button>
			</li>
		{/each}
	</ul>

	<!-- svelte-ignore a11y_no_noninteractive_element_interactions -->
	<div
		class={['terminal', { open }]}
		role="group"
		aria-label="Terminal"
		inert={!open}
		bind:this={terminal}
		onkeydown={(event) => event.key === 'Escape' && logOut()}
	>
		<div class="lines">
			<p>Welcome to Ubuntu 26.04 LTS</p>
			<p>Last login: today at 9:41 from your Mac</p>
			<p>{server.user}@{server.name.toLowerCase()}:~$ <i></i></p>
		</div>
		<div class="end">
			<p role="status">{#if open}You’re in.<br />0 characters typed.{/if}</p>
			<button class="solid" onclick={logOut}>Log out</button>
		</div>
		<span class="face"><Character /></span>
	</div>
</div>

<style>
	.stage {
		position: relative;
		flex: 1;
		display: grid;
		/* The list and the logged-in screen share one cell, so there is always room for the taller. */
		grid-template-areas: 'both';
		min-height: 26rem;
	}

	ul {
		position: relative;
		grid-area: both;
		display: grid;
		grid-auto-rows: 1fr;
		margin: 0;
		padding: 0;
		list-style: none;
	}

	/* The one dark band slides to the chosen row, and the mascot hops along. */
	ul::before {
		content: '';
		position: absolute;
		inset: 0 0 auto;
		height: calc(100% / var(--rows));
		background: var(--forest);
		translate: 0 calc(100% * var(--row));
		transition: translate 320ms var(--ease);
	}

	li {
		display: grid;
	}

	li button {
		position: relative;
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 0 2rem;
		overflow: hidden;
		padding: 0.5rem var(--side);
		text-align: start;
	}

	.selected {
		color: var(--ink);
	}

	li button:focus-visible {
		outline-offset: -8px;
	}

	.name {
		/* The letters sit low in their line and off its edge. */
		translate: -0.04em -0.04em;
		font: 400 clamp(3.25rem, min(7.5vw, 11svh), 10rem) / 1 var(--display);
	}

	.address {
		font-size: clamp(1rem, 1.5vw, 1.5rem);
		font-weight: 500;
	}

	/* The way in, on the chosen row only. The address moves over to let it in. */
	.login {
		display: none;
	}

	@media (min-width: 64rem) {
		.address {
			margin-inline-start: auto;
			translate: 9rem 0;
			transition: translate 260ms var(--ease);
		}

		.login {
			display: grid;
			place-items: center;
			width: 7rem;
			height: 3rem;
			border-radius: 999px;
			background: var(--mint);
			color: var(--forest);
			font-weight: 600;
			scale: 0;
			transition: scale 200ms var(--ease);
		}

		.selected .address {
			translate: 0;
		}

		.selected .login {
			scale: 1;
			transition: scale 400ms var(--spring);
		}
	}

	li .face {
		position: absolute;
		right: 41%;
		bottom: 0;
		width: clamp(6rem, min(11vw, 15.5svh), 14rem);
		/* There is one mascot: it ducks out of a row and jumps up in the next. */
		translate: 0 110%;
		transition: translate 260ms var(--ease);
	}

	.selected .face {
		translate: 0 10%;
		transition: translate 480ms var(--spring);
	}

	/* Grows out of the row that was clicked, and shrinks back into it. */
	.terminal {
		position: relative;
		grid-area: both;
		display: flex;
		flex-direction: column;
		justify-content: space-between;
		gap: 2rem;
		overflow: hidden;
		padding: 2.25rem var(--side);
		background: var(--forest);
		color: var(--ink);
		clip-path: inset(
			calc(100% * var(--row) / var(--rows)) 0 calc(100% * (var(--rows) - var(--row) - 1) / var(--rows))
		);
		visibility: hidden;
		transition:
			clip-path 260ms var(--ease),
			visibility 260ms;
	}

	.open {
		clip-path: inset(0);
		visibility: visible;
		/* Visible at once: a hidden button can’t take the keyboard. */
		transition: clip-path 420ms var(--ease);
	}

	.lines {
		color: var(--mint);
		font: 400 clamp(1rem, min(1.9vw, 2.8svh), 1.75rem) / 1.6 var(--code);
		letter-spacing: -0.02em;
	}

	i {
		display: inline-block;
		width: 0.6em;
		height: 1.15em;
		background: currentColor;
		vertical-align: text-bottom;
	}

	.end {
		display: grid;
		justify-items: start;
		gap: 1.5rem;
	}

	.end .solid {
		background: var(--mint);
		color: var(--forest);
	}

	.end p {
		font: 400 clamp(2.5rem, min(6.4vw, 8.5svh), 7rem) / 1.05 var(--display);
		/* The words only come with the login; their room is there before. */
		min-height: 2lh;
	}

	.terminal .face {
		position: absolute;
		right: var(--side);
		bottom: 0;
		width: clamp(8rem, 27vw, 30rem);
		translate: 0 12%;
	}

	@media (max-width: 48rem) {
		li button {
			flex-direction: column;
			align-items: start;
			justify-content: center;
			padding-block: 1rem;
		}

		li .face {
			right: var(--side);
			/* What the longest address leaves free. */
			width: min(6.5rem, 100vw - 16.5rem);
		}
	}

	@media (prefers-reduced-motion: reduce) {
		ul::before,
		.terminal,
		li .face,
		.address,
		.login {
			transition: none;
		}
	}

	@media (prefers-reduced-motion: no-preference) {
		/* The opening: the band sweeps in, and the names come up one after another. */
		ul::before {
			animation: sweep 900ms 250ms var(--ease) both;
		}

		.name {
			animation: rise 900ms calc(450ms + var(--turn) * 110ms) var(--ease) both;
		}

		li .face {
			animation: rise 700ms calc(900ms + var(--turn) * 110ms) var(--spring) backwards;
		}

		/* Logging in: the dark band fills the list, the lines print, the mascot jumps up. */
		.lines p,
		.end {
			opacity: 0;
		}

		.end {
			translate: 0 3rem;
		}

		.terminal .face {
			translate: 0 110%;
		}

		.open .lines p {
			opacity: 1;
			transition: opacity 1ms 260ms;
		}

		.open .lines p:nth-child(2) {
			transition-delay: 380ms;
		}

		.open .lines p:nth-child(3) {
			transition-delay: 560ms;
		}

		.open .end {
			opacity: 1;
			translate: 0 0;
			transition:
				opacity 500ms 500ms var(--ease),
				translate 700ms 500ms var(--ease);
		}

		.terminal.open .face {
			translate: 0 12%;
			transition: translate 700ms 420ms var(--spring);
		}
	}

	@keyframes sweep {
		from {
			clip-path: inset(0 100% 0 0);
		}

		to {
			clip-path: inset(0);
		}
	}

	@keyframes rise {
		from {
			translate: 0 130%;
		}
	}
</style>
