<script lang="ts">
	import { ComputerIcon, Moon02Icon, Sun03Icon } from '@hugeicons/core-free-icons';
	import { HugeiconsIcon } from '@hugeicons/svelte';
	import { onMount } from 'svelte';
	import SegmentedControl from './ui/SegmentedControl.svelte';

	let mode = $state<string | null>('system');

	// app.html has already applied the saved theme; this only shows which one it is.
	onMount(() => {
		mode = localStorage.getItem('theme') ?? 'system';
	});

	function pick(value: string | null) {
		mode = value;
		if (!value || value === 'system') {
			delete document.documentElement.dataset.theme;
			localStorage.removeItem('theme');
		} else {
			document.documentElement.dataset.theme = value;
			localStorage.setItem('theme', value);
		}
	}
</script>

{#snippet system()}<HugeiconsIcon icon={ComputerIcon} size={16} />{/snippet}
{#snippet light()}<HugeiconsIcon icon={Sun03Icon} size={16} />{/snippet}
{#snippet dark()}<HugeiconsIcon icon={Moon02Icon} size={16} />{/snippet}

<SegmentedControl
	label="Theme"
	options={[
		{ value: 'system', label: 'System', icon: system, square: true },
		{ value: 'light', label: 'Light', icon: light, square: true },
		{ value: 'dark', label: 'Dark', icon: dark, square: true }
	]}
	bind:value={() => mode, pick}
/>
