<script lang="ts">
	/** The app's mascot, with the same shapes as Mascot.swift. `glyph` is the one-color top bar version, `body` the server without its tile, in that color. */
	let { size = 32, glyph = false, body, worried = false }: { size?: number; glyph?: boolean; body?: string; worried?: boolean } = $props();
	const id = $props.id();
</script>

{#snippet server()}
	<path fill="#21264d" d="M29 84h6v9h-6a4 4 0 0 1-4-4v-5ZM35 84h4v5a4 4 0 0 1-4 4ZM61 84h14v5a4 4 0 0 1-4 4h-6a4 4 0 0 1-4-4ZM48 9h4v13h-4Z" />
	<circle cx="50" cy="9" r="5.5" fill="#ff9ead" />
	<rect x="12" y="62" width="76" height="26" rx="10" fill={body ?? '#ccd9f7'} />
	<rect x="12" y="19" width="76" height="46" rx="15" fill="#fff" />
	<g fill="#21264d"><circle cx="34" cy="39" r="5.5" /><circle cx="66" cy="39" r="5.5" /></g>
	<g fill="#fff"><circle cx="35.8" cy="37" r="1.8" /><circle cx="67.8" cy="37" r="1.8" /></g>
	<g fill="#ff9ead"><circle cx="23" cy="49" r="4.2" /><circle cx="77" cy="49" r="4.2" /></g>
	<path d={worried ? 'M43 54Q50 45 57 54' : 'M42.5 47Q50 59 57.5 47'} fill="none" stroke="#21264d" stroke-width="3.6" stroke-linecap="round" />
	<circle cx="25" cy="76" r="3.6" fill="#33cc85" />
	<circle cx="36" cy="76" r="3.6" fill="#ffc240" />
	<rect x="52" y="74" width="25" height="4" rx="2" fill="#21264d" opacity=".35" />
{/snippet}

{#if glyph}
	<svg width={size} height={size} viewBox="0 0 100 100" aria-hidden="true">
		<mask id="{id}-smile">
			<rect width="100" height="100" fill="#fff" />
			<path d="M39 48Q50 62 61 48" fill="none" stroke="#000" stroke-width="6.5" stroke-linecap="round" />
		</mask>
		<path
			mask="url(#{id}-smile)"
			fill="currentColor"
			fill-rule="evenodd"
			d="M46 8a4 4 0 0 1 8 0v8h23a17 17 0 0 1 17 17v16a17 17 0 0 1-17 17H23A17 17 0 0 1 6 49V33a17 17 0 0 1 17-17h23ZM25 36a7 7 0 1 0 14 0a7 7 0 1 0-14 0ZM61 36a7 7 0 1 0 14 0a7 7 0 1 0-14 0ZM16 72h68a10 10 0 0 1 10 10v2a10 10 0 0 1-10 10H16A10 10 0 0 1 6 84v-2a10 10 0 0 1 10-10ZM19 83a5 5 0 1 0 10 0a5 5 0 1 0-10 0Z"
		/>
	</svg>
{:else if body}
	<svg width={size} height={size * 0.9} viewBox="8 3 84 91" aria-hidden="true">{@render server()}</svg>
{:else}
	<svg width={size} height={size} viewBox="0 0 100 100" aria-hidden="true">
		<defs>
			<linearGradient id="{id}-sky" x2="0" y2="1">
				<stop stop-color="#7dabff" />
				<stop offset="1" stop-color="#6b66f2" />
			</linearGradient>
		</defs>
		<rect width="100" height="100" rx="23" fill="url(#{id}-sky)" />
		<g transform="translate(11 11) scale(.78)">{@render server()}</g>
	</svg>
{/if}
