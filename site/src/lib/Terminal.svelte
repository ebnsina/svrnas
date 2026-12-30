<script lang="ts">
	import Button from './ui/Button.svelte';
	import { session } from './session.svelte.ts';

	const server = $derived(session.tab.server);
</script>

<div class="terminal" role="group" aria-label="Terminal">
	<div class="tabs">
		<span class="lights" aria-hidden="true"><i></i><i></i><i></i></span>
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
	<div class="foot">
		<p role="status">{session.note}</p>
		{#if server}
			<Button variant="outline" size="small" onclick={() => session.logOut()}>Log out</Button>
		{/if}
	</div>
</div>

<style>
	.terminal {
		/* The same terminal in both page themes. */
		color-scheme: dark;
		display: flex;
		flex-direction: column;
		min-width: 0;
		height: 19rem;
		border-radius: 14px 14px 0 0;
		background: #131417;
		box-shadow: 0 30px 80px -20px rgb(20 16 70 / 0.6);
		color: #e9eaee;
	}

	.tabs {
		display: flex;
		align-items: center;
		gap: 0.25rem;
		padding: 0.625rem 0.75rem;
		overflow-x: auto;
	}

	.lights {
		display: flex;
		gap: 0.5rem;
		padding: 0 0.875rem 0 0.375rem;
	}

	.lights i {
		width: 0.75rem;
		height: 0.75rem;
		border-radius: 50%;
		background: #3a3c45;
	}

	.tabs button {
		min-height: 2rem;
		padding: 0 0.875rem;
		border: 0;
		border-radius: 7px;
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
		padding: 0.5rem 1.375rem;
		font: 400 0.875rem/1.8 var(--font-code);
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
		height: 1.0625rem;
		background: #8fd6a4;
		vertical-align: text-bottom;
	}

	/* The lines arrive in the order a login prints them. */
	.login p {
		transition: opacity 160ms var(--kit-ease);

		@starting-style {
			opacity: 0;
		}
	}

	.login p:nth-child(2) {
		transition-delay: 80ms;
	}

	.login p:nth-child(3) {
		transition-delay: 160ms;
	}

	.foot {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 1rem;
		min-height: 2.75rem;
		padding: 0.625rem 1.375rem;
		background: #1c1d22;
		font-size: 0.9375rem;
	}

	@media (hover: hover) and (pointer: fine) {
		.tabs button:hover {
			color: #fff;
		}
	}

	@media (pointer: coarse) {
		.tabs button {
			min-height: 2.75rem;
		}
	}

	@media (max-width: 56rem) {
		.screen {
			font-size: 0.8125rem;
		}

		.foot {
			min-height: 3.5rem;
			line-height: 1.4;
		}
	}
</style>
