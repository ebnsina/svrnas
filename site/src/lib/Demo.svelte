<script lang="ts">
	import Button from './ui/Button.svelte';
	import Mascot from './Mascot.svelte';
	import { servers, Session } from './session.svelte.ts';

	const session = new Session();
	const server = $derived(session.tab.server);
</script>

<div class="demo" role="group" aria-label="Try Svrnas">
	<div class="bar" aria-hidden="true">
		<span class="app">Rex</span><span>File</span><span>Edit</span><span>View</span>
		<span class="glyph"><Mascot glyph size={16} /></span>
	</div>
	<div class="desk">
		<div class="terminal">
			<div class="tabs">
				{#each session.tabs as tab (tab.id)}
					<button aria-pressed={tab.id === session.active} onclick={() => (session.active = tab.id)}>
						{tab.server?.name ?? 'zsh'}
					</button>
				{/each}
			</div>
			<div class="screen">
				{#if session.tab.fromPrompt}
					<p><b>~</b> ❯ {#if !server}<i class="cursor"></i>{/if}</p>
				{/if}
				{#if server}
					{#key server.id + session.active}
						<div class="login">
							<p>Welcome to Ubuntu 26.04 LTS</p>
							<p class="quiet">Last login: today at 9:41 from your Mac</p>
							<p><b>{server.user}@{server.id}</b>:~$ <i class="cursor"></i></p>
						</div>
					{/key}
				{/if}
			</div>
			{#if server}
				<div class="logout">
					<Button variant="outline" size="small" onclick={() => session.logOut()}>Log out</Button>
				</div>
			{/if}
		</div>
		<div class="panel">
			<ul>
				{#each servers as item (item.id)}
					<li>
						<button onclick={() => session.connect(item)}>
							<span class="tile" style:background={item.color} aria-hidden="true">{item.name[0]}</span>
							<span class="words"><strong>{item.name}</strong><small>{item.user}@{item.address}</small></span>
						</button>
					</li>
				{/each}
			</ul>
		</div>
	</div>
	<p class="note" role="status">{session.note}</p>
</div>

<style>
	.demo {
		width: 100%;
		overflow: hidden;
		background: linear-gradient(160deg, #a9c6ff, #7f7bf4 60%, #6b5fe0);
		color: #16182b;
		text-align: start;
	}

	.bar {
		display: flex;
		align-items: center;
		gap: 1.125rem;
		padding: 0.375rem 1.25rem;
		background: rgb(255 255 255 / 0.55);
		font-size: 0.8125rem;
	}

	.app {
		font-weight: 700;
	}

	.glyph {
		--glyph-gap: #e3ebff;
		display: grid;
		place-items: center;
		width: 2rem;
		height: 1.5rem;
		margin-inline: auto 7.625rem;
		border-radius: 5px;
		background: rgb(255 255 255 / 0.6);
	}

	.desk {
		position: relative;
		height: 24rem;
		padding: 2.25rem 2.5rem 0;
	}

	.terminal {
		/* The same terminal in both page themes. */
		color-scheme: dark;
		position: relative;
		display: flex;
		flex-direction: column;
		box-sizing: border-box;
		width: 74%;
		height: 100%;
		border-radius: 10px 10px 0 0;
		background: #131417;
		box-shadow: 0 24px 60px -20px rgb(20 16 70 / 0.6);
		color: #e9eaee;
	}

	.tabs {
		display: flex;
		gap: 0.25rem;
		padding: 0.5rem;
		padding-inline-end: 9rem;
		overflow-x: auto;
	}

	.tabs button {
		min-height: 2rem;
		padding: 0 0.75rem;
		border: 0;
		border-radius: 6px;
		background: none;
		color: #a9acb8;
		font: 500 0.8125rem var(--font);
		white-space: nowrap;
		cursor: pointer;
	}

	.tabs button[aria-pressed='true'] {
		background: #282a31;
		color: #fff;
	}

	.screen {
		flex: 1;
		padding: 0.75rem 1.25rem;
		font: 400 0.8125rem/1.75 var(--font-code);
	}

	.screen b {
		color: #8fd6a4;
		font-weight: 500;
	}

	.quiet {
		color: #a9acb8;
	}

	.cursor {
		display: inline-block;
		width: 0.5rem;
		height: 1rem;
		background: #8fd6a4;
		vertical-align: text-bottom;
	}

	.login {
		transition: opacity 200ms var(--kit-ease);

		@starting-style {
			opacity: 0;
		}
	}

	.logout {
		padding: 1rem 1.25rem;
	}

	.panel {
		position: absolute;
		top: 0.5rem;
		right: 1.25rem;
		width: 17rem;
		padding: 0.5rem;
		border-radius: 14px;
		background: var(--kit-surface);
		box-shadow: 0 20px 50px -12px rgb(20 16 70 / 0.55);
		color: var(--kit-ink);
	}

	ul {
		display: grid;
		gap: 2px;
		margin: 0;
		padding: 0;
		list-style: none;
	}

	li button {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		width: 100%;
		padding: 0.5rem;
		border: 0;
		border-radius: 10px;
		background: none;
		color: inherit;
		font: inherit;
		text-align: start;
		cursor: pointer;
		transition: transform var(--kit-press) var(--kit-ease);
	}

	li button:active {
		transform: scale(0.97);
	}

	.tile {
		display: grid;
		flex: none;
		place-items: center;
		width: 2.25rem;
		height: 2.25rem;
		border-radius: 9px;
		color: #fff;
		font-weight: 700;
	}

	.words {
		display: grid;
		min-width: 0;
		line-height: 1.35;
	}

	strong {
		font-size: 0.9375rem;
		font-weight: 600;
	}

	small {
		overflow: hidden;
		color: var(--kit-ink-muted);
		font-size: 0.8125rem;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.note {
		position: relative;
		padding: 0.875rem 1.25rem;
		background: #16182b;
		color: #fff;
		font-size: 0.9375rem;
		text-align: center;
	}

	@media (hover: hover) and (pointer: fine) {
		li button:hover {
			background: var(--kit-fill);
		}

		.tabs button:hover {
			color: #fff;
		}
	}

	@media (max-width: 48rem) {
		.bar span:not(.app, .glyph) {
			display: none;
		}

		.glyph {
			margin-inline-end: 0;
		}

		.desk {
			display: flex;
			flex-direction: column-reverse;
			gap: 1rem;
			height: auto;
			padding: 0.5rem 0.75rem 0;
		}

		.panel {
			position: static;
			box-sizing: border-box;
			width: 100%;
		}

		.terminal {
			width: 100%;
			height: 15.5rem;
		}

		.tabs {
			padding-inline-end: 0.5rem;
		}

		.tabs button {
			min-height: 2.75rem;
		}

		.note {
			display: grid;
			place-items: center;
			min-height: 3rem;
		}
	}

	@media (prefers-reduced-motion: reduce) {
		li button:active {
			transform: none;
		}
	}
</style>
