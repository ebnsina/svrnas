<!-- The hills behind the hero and the closing: day in the light theme, night in the dark one. -->
<svg class="wallpaper" viewBox="0 180 1600 420" preserveAspectRatio="none" aria-hidden="true">
	<path class="far" d="M0 300C180 190 330 210 520 280S900 190 1090 230 1420 330 1600 220V600H0Z" />
	<path class="middle" d="M0 400C220 300 400 330 640 390S1050 420 1240 340 1500 320 1600 360V600H0Z" />
	<path class="near" d="M0 470C260 520 460 420 760 470S1240 540 1600 440V600H0Z" />
</svg>

<style>
	.wallpaper {
		position: absolute;
		inset: auto 0 0;
		z-index: -1;
		width: 100%;
		min-height: 18rem;
		max-height: 24rem;
	}

	.far {
		fill: light-dark(#b9ccff, #232a5c);
	}

	.middle {
		fill: light-dark(#8fa6fb, #2d2f74);
	}

	.near {
		fill: light-dark(#6b66f2, #3d3a9c);
	}
</style>
