import type { Attachment } from 'svelte/attachments';

export const still = () => matchMedia('(prefers-reduced-motion: reduce)').matches;

/** Brings an element in when it is reached. Only what is still below the screen waits; app.css has the look. */
export const reveal: Attachment<HTMLElement> = (node) => {
	if (still() || node.getBoundingClientRect().top < innerHeight) return;
	node.dataset.reveal = 'wait';
	const watcher = new IntersectionObserver(
		([entry]) => {
			if (!entry.isIntersecting) return;
			node.dataset.reveal = 'go';
			watcher.disconnect();
		},
		{ rootMargin: '0px 0px -12% 0px' }
	);
	watcher.observe(node);
	return () => watcher.disconnect();
};

/** Reports how far a tall section has scrolled past, from 0 to 1. */
export const scrub =
	(report: (progress: number) => void): Attachment<HTMLElement> =>
	(node) => {
		if (still()) return report(1);
		const measure = () => {
			const { top, height } = node.getBoundingClientRect();
			report(Math.min(1, Math.max(0, -top / (height - innerHeight))));
		};
		measure();
		addEventListener('scroll', measure, { passive: true });
		addEventListener('resize', measure);
		return () => {
			removeEventListener('scroll', measure);
			removeEventListener('resize', measure);
		};
	};

const watching = new Set<Element>();
let frame = 0;

function look({ clientX, clientY }: PointerEvent) {
	cancelAnimationFrame(frame);
	frame = requestAnimationFrame(() => {
		// Measured together first, then moved, so the browser lays the page out once.
		const eyes = [...watching].map((node) => ({ node, box: node.getBoundingClientRect() }));
		for (const { node, box } of eyes) {
			const x = clientX - (box.left + box.width / 2);
			const y = clientY - (box.top + box.height * 0.4);
			const reach = 6 / Math.max(Math.hypot(x, y), 60);
			(node as SVGElement).style.setProperty('--look', `${x * reach}px ${y * reach}px`);
		}
	});
}

/** Makes a character's eyes follow the pointer. */
export const follow: Attachment<Element> = (node) => {
	if (still() || !matchMedia('(pointer: fine)').matches) return;
	if (!watching.size) addEventListener('pointermove', look, { passive: true });
	watching.add(node);
	return () => {
		watching.delete(node);
		if (!watching.size) removeEventListener('pointermove', look);
	};
};
