<script lang="ts">
	import { Search01Icon } from '@hugeicons/core-free-icons';
	import { HugeiconsIcon } from '@hugeicons/svelte';
	import ServerRow from './ServerRow.svelte';
	import { session } from './session.svelte.ts';

	function onkeydown(event: KeyboardEvent) {
		if (event.key === 'ArrowDown') session.move(1);
		else if (event.key === 'ArrowUp') session.move(-1);
		else if (event.key === 'Enter') session.connectSelected();
		else return;
		event.preventDefault();
	}
</script>

<div class={['panel', { closed: !session.open }]} id="panel" role="group" aria-label="Try Svrnas">
	<label>
		<HugeiconsIcon icon={Search01Icon} size={18} />
		<input
			type="text"
			placeholder="Find a server"
			aria-label="Find a server"
			autocomplete="off"
			spellcheck="false"
			bind:value={session.query}
			{onkeydown}
		/>
	</label>
	<ul>
		{#each session.results as server, index (server.id)}
			<li>
				<button
					class={{ selected: index === session.selected }}
					onpointerenter={() => (session.selected = index)}
					onfocus={() => (session.selected = index)}
					onclick={() => session.connect(server)}
				>
					<ServerRow {server} />
				</button>
			</li>
		{:else}
			<li class="none">No server matches “{session.query}”.</li>
		{/each}
	</ul>
</div>

<style>
	.panel {
		position: relative;
		box-sizing: border-box;
		width: 100%;
		min-height: 18.25rem;
		padding: 0.625rem;
		border-radius: 16px;
		background: var(--kit-surface);
		box-shadow:
			0 0 0 1px light-dark(transparent, #34343a),
			0 30px 70px -20px rgb(20 16 70 / 0.5);
		transform-origin: calc(100% - 6.125rem) 0;
		transition:
			opacity 180ms var(--kit-ease),
			transform 180ms var(--kit-ease),
			visibility 180ms;
	}

	.panel::before {
		position: absolute;
		top: -7px;
		right: calc(6.125rem - 9px);
		width: 18px;
		height: 18px;
		border-radius: 4px;
		background: inherit;
		content: '';
		rotate: 45deg;
	}

	.closed {
		visibility: hidden;
		opacity: 0;
		transform: scale(0.96);
		transition-duration: 120ms;
	}

	label {
		position: relative;
		display: flex;
		align-items: center;
		gap: 0.625rem;
		padding: 0 0.625rem;
		color: var(--kit-ink-muted);
	}

	input {
		flex: 1;
		min-width: 0;
		height: 2.75rem;
		padding: 0;
		border: 0;
		outline: 0;
		background: none;
		color: var(--kit-ink);
		font: inherit;
	}

	input::placeholder {
		color: var(--kit-ink-muted);
		opacity: 1;
	}

	ul {
		display: grid;
		gap: 2px;
		margin: 0.25rem 0 0;
		padding: 0;
		list-style: none;
	}

	button {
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

	.selected {
		background: var(--kit-fill);
	}

	button:active {
		transform: scale(0.97);
	}

	.none {
		padding: 2rem 0.5rem;
		color: var(--kit-ink-muted);
		text-align: center;
	}

	@media (max-width: 56rem) {
		.panel::before {
			display: none;
		}
	}

	@media (prefers-reduced-motion: reduce) {
		.closed,
		button:active {
			transform: none;
		}
	}
</style>
