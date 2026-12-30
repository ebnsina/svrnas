import AxeBuilder from '@axe-core/playwright';
import { expect, test } from '@playwright/test';

test.beforeEach(async ({ page }) => {
	await page.goto('./');
	await page.locator('html[data-ready]').waitFor();
});

test('a click logs in, and logging out goes back to the list', async ({ page }) => {
	const terminal = page.getByRole('group', { name: 'Terminal' });
	const row = page.getByRole('button', { name: 'Database admin' });
	await row.click();
	await expect(terminal).toContainText('admin@database');
	await expect(terminal.getByRole('status')).toContainText('You’re in');
	await terminal.getByRole('button', { name: 'Log out' }).click();
	await expect(terminal).toBeHidden();
	await expect(row).toBeFocused();
});

test('the mascot hops down the list once, and stops for a visitor', async ({ page }) => {
	const chosen = page.locator('li button.selected');
	await expect(chosen).toContainText('Media', { timeout: 5000 });
	await expect(chosen).toContainText('Blog', { timeout: 5000 });
	await page.reload();
	await expect(chosen).toContainText('Database', { timeout: 5000 });
	await page.getByRole('button', { name: 'Staging deploy' }).focus();
	await page.waitForTimeout(1400); // Two hops' worth: it must not move on.
	await expect(chosen).toContainText('Staging');
});

test('the list works from the keyboard', async ({ page }) => {
	await page.getByRole('button', { name: 'Blog ubuntu' }).focus();
	await page.keyboard.press('ArrowUp');
	await page.keyboard.press('ArrowDown');
	await page.keyboard.press('ArrowDown');
	await page.keyboard.press('Enter');
	await expect(page.getByRole('group', { name: 'Terminal' })).toContainText('ubuntu@media');
	await page.keyboard.press('Escape');
	await expect(page.getByRole('button', { name: 'Media ubuntu' })).toBeFocused();
});

test('scrolling types the command, then offers one click', async ({ page }) => {
	const scene = page.getByRole('region', { name: 'The same login, by hand' });
	await expect(scene).toContainText('0 characters');
	const scrollTo = (share: number) =>
		scene.evaluate((node, share) => {
			const top = node.getBoundingClientRect().top + scrollY;
			window.scrollTo({ top: top + (node.clientHeight - innerHeight) * share, behavior: 'instant' });
		}, share);
	await scrollTo(0.36);
	await expect(scene).toContainText('29 characters');
	await scrollTo(1);
	await expect(scene).toContainText('58 characters');
	await expect(scene.locator('.click')).toHaveClass(/on/);
});

test('the install film plays once it is reached, and again on request', async ({ page }) => {
	const now = page.locator('.film li.now');
	await page.locator('.film .stage').scrollIntoViewIfNeeded();
	await expect(now).toContainText('Download');
	await expect(now).toContainText('Drag it', { timeout: 5000 });
	await expect(now).toContainText('Allow it', { timeout: 5000 });
	await expect(now).toContainText('Look up', { timeout: 8000 });
	await page.getByRole('button', { name: 'Play it again' }).click();
	await expect(now).toContainText('Download');
});

test('without motion everything is simply there', async ({ page }) => {
	await page.emulateMedia({ reducedMotion: 'reduce' });
	await page.reload();
	await page.locator('html[data-ready]').waitFor();
	await expect(page.getByText('58 characters')).toBeVisible();
	await expect(page.locator('.film li.now')).toContainText('Look up');
	await expect(page.locator('[data-reveal]')).toHaveCount(0);
});

for (const [width, height] of [
	[320, 640],
	[390, 844],
	[844, 390],
	[1024, 768],
	[1280, 640],
	[1512, 860],
	[1920, 940]
]) {
	test(`nothing covers or cuts off the words: ${width}x${height}`, async ({ page }) => {
		await page.emulateMedia({ reducedMotion: 'reduce' });
		await page.setViewportSize({ width, height });
		const box = async (selector: string) => (await page.locator(selector).boundingBox())!;
		expect((await box('header')).height, 'the header stays on one line').toBeLessThanOrEqual(80);
		for (const name of ['Blog', 'Staging']) {
			await page.getByRole('button', { name }).focus();
			const address = await box('.selected .address');
			const mascot = await box('.selected .face');
			const beside = mascot.x >= address.x + address.width || mascot.x + mascot.width <= address.x;
			expect(beside, `the mascot covers the address of ${name}`).toBe(true);
		}
		const before = (await box('.hero > .stage')).height;
		await page.getByRole('button', { name: 'Blog' }).click();
		expect((await box('.hero > .stage')).height, 'logging in moves nothing').toBeCloseTo(before, 0);
		const [lines, end, terminal] = [await box('.lines'), await box('.end'), await box('.terminal.open')];
		expect(end.y).toBeGreaterThanOrEqual(lines.y + lines.height);
		expect(end.y + end.height).toBeLessThanOrEqual(terminal.y + terminal.height);
		const command = await page
			.locator('.command code > span')
			.evaluateAll((parts) => Math.max(...parts.map((part) => part.getBoundingClientRect().right)));
		expect(command).toBeLessThanOrEqual(width - 16);
	});
}

for (const width of [320, 390, 768]) {
	test(`the page doesn't slide sideways while things move: ${width}`, async ({ page }) => {
		await page.setViewportSize({ width, height: 844 });
		expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBe(width);
	});
}

for (const [width, height] of [
	[1024, 768],
	[1440, 900],
	[1512, 860],
	[1920, 940],
	[2560, 1300]
]) {
	test(`the headline and the whole list fit the first screen: ${width}x${height}`, async ({ page }) => {
		await page.emulateMedia({ reducedMotion: 'reduce' });
		await page.setViewportSize({ width, height });
		const last = (await page.getByRole('button', { name: 'Staging deploy' }).boundingBox())!;
		expect(last.y + last.height).toBeLessThanOrEqual(height + 1);
	});
}

test('every link on this site leads somewhere', async ({ page, request }) => {
	const links = await page
		.locator('a[href]')
		.evaluateAll((all) => all.map((a) => (a as HTMLAnchorElement).href));
	for (const link of new Set(links.filter((link) => link.includes('localhost')))) {
		const url = new URL(link);
		expect((await request.get(link)).status(), link).toBe(200);
		if (url.hash) await expect(page.locator(url.hash), link).toHaveCount(1);
	}
	await expect(page.getByRole('link', { name: 'Download for Mac' })).toHaveCount(2);
	for (const file of ['icon.png', 'og.png', 'robots.txt', 'sitemap.xml', 'llms.txt'])
		expect((await request.get(file)).status(), file).toBe(200);
});

test('a missing page is explained', async ({ page }) => {
	await page.goto('nope');
	await expect(page.getByRole('heading', { level: 1 })).toHaveText('This page doesn’t exist');
	await page.getByRole('link', { name: 'Go to the home page' }).click();
	await expect(page.getByRole('heading', { level: 1 })).toContainText('Click a server');
});

for (const width of [390, 1440])
	test(`accessible and never wider than the screen: ${width}`, async ({ page }) => {
		await page.emulateMedia({ reducedMotion: 'reduce' });
		await page.setViewportSize({ width, height: 900 });
		expect((await new AxeBuilder({ page }).analyze()).violations).toEqual([]);
		await page.getByRole('button', { name: 'Blog ubuntu' }).click();
		expect((await new AxeBuilder({ page }).analyze()).violations).toEqual([]);
		expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBe(width);
	});
