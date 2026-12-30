<script lang="ts">
	import { tick } from 'svelte';
	import Character, { type Kind } from './Character.svelte';

	/** The demo: a list of servers the size of the screen. A click logs in to one, as the app does. */
	const servers: Record<'name' | 'user' | 'address' | 'color' | 'friend', string>[] = [
		{ name: 'Blog', user: 'ubuntu', address: 'blog.example.com', color: 'var(--yellow)', friend: 'var(--coral)' },
		{ name: 'Database', user: 'admin', address: '10.0.0.12', color: 'var(--coral)', friend: 'var(--yellow)' },
		{ name: 'Media', user: 'ubuntu', address: 'media.example.com', color: 'var(--sky)', friend: 'var(--pink)' },
		{ name: 'Staging', user: 'deploy', address: 'staging.example.com', color: 'var(--green)', friend: 'var(--sky)' }
	];
	const kind = (name: string) => name.toLowerCase() as Kind;
	let selected = $state(0);
	let open = $state(false);
	let list: HTMLElement;
	let terminal: HTMLElement;
	const server = $derived(servers[selected]);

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
		{#each servers as { name, user, address, color, friend }, index (name)}
			<li style:--band={color} style:--turn={index}>
				<button
					class={{ selected: index === selected }}
					onpointerenter={() => (selected = index)}
					onfocus={() => (selected = index)}
					onclick={() => logIn(index)}
				>
					<span class="name">{name}</span>
					<span class="face"><Character kind={kind(name)} color={friend} /></span>
					<span class="address">{user}@{address}</span>
				</button>
			</li>
		{/each}
	</ul>

	<!-- svelte-ignore a11y_no_noninteractive_element_interactions -->
	<div
		class={['terminal', { open }]}
		role="group"
		aria-label="Terminal"
		style:--band={server.color}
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
		<span class="face"><Character kind={kind(server.name)} color={server.friend} /></span>
	</div>
</div>

<style>
	.stage {
		position: relative;
		flex: 1;
		display: grid;
		color: var(--plum);
	}

	ul {
		display: grid;
		grid-auto-rows: 1fr;
		margin: 0;
		padding: 0;
		list-style: none;
	}

	li {
		display: grid;
		background: var(--band);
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

	li button:focus-visible {
		outline-offset: -8px;
	}

	.name {
		/* The letters sit low in their line and off its edge. */
		translate: -0.04em -0.04em;
		font: 400 clamp(3.5rem, min(9.4vw, 14svh), 11rem) / 1 var(--display);
		letter-spacing: -0.02em;
	}

	.address {
		font-size: clamp(1rem, 1.5vw, 1.5rem);
		font-weight: 500;
	}

	li .face {
		position: absolute;
		right: 34%;
		bottom: 0;
		width: clamp(6.5rem, min(13vw, 19svh), 15rem);
		/* Everyone peeks over the edge; the chosen one jumps up. */
		translate: 0 34%;
		transition: translate 260ms var(--ease);
	}

	.selected .face {
		translate: 0 10%;
		transition: translate 480ms var(--spring);
	}

	/* Grows out of the row that was clicked, and shrinks back into it. */
	.terminal {
		position: absolute;
		inset: 0;
		display: flex;
		flex-direction: column;
		justify-content: space-between;
		gap: 2rem;
		overflow: hidden;
		padding: 2.25rem var(--side);
		background: var(--band);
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
		font: 400 clamp(1rem, 1.9vw, 1.75rem) / 1.6 var(--code);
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

	.end p {
		font: 400 clamp(2.5rem, min(6.4vw, 11svh), 7rem) / 0.95 var(--display);
		letter-spacing: -0.02em;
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
		}
	}

	@media (prefers-reduced-motion: reduce) {
		.terminal,
		li .face {
			transition: none;
		}
	}

	@media (prefers-reduced-motion: no-preference) {
		/* The opening: the bands sweep in one after another, bringing their names. */
		li {
			animation: sweep 900ms calc(250ms + var(--turn) * 110ms) var(--ease) both;
		}

		.name {
			animation: rise 900ms calc(450ms + var(--turn) * 110ms) var(--ease) both;
		}

		li .face {
			animation: rise 700ms calc(900ms + var(--turn) * 110ms) var(--spring) backwards;
		}

		/* Logging in: the color fills the screen, the lines print, the friend jumps up. */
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
