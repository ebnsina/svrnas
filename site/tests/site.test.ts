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

test('the theme is remembered', async ({ page }) => {
	await page.getByRole('button', { name: 'Switch between light and dark' }).click();
	await page.reload();
	await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
});

test('every link on this site leads somewhere', async ({ page, request }) => {
	const links = await page
		.locator('a[href]')
		.evaluateAll((all) => all.map((a) => (a as HTMLAnchorElement).href));
	for (const link of new Set(links.filter((link) => link.includes('localhost')))) {
		const url = new URL(link);
		expect((await request.get(link)).status(), link).toBe(200);
		if (url.hash) await expect(page.locator(url.hash), link).toHaveCount(1);
	}
	for (const file of ['icon.png', 'og.png', 'robots.txt', 'sitemap.xml', 'llms.txt'])
		expect((await request.get(file)).status(), file).toBe(200);
});

test('a missing page is explained', async ({ page }) => {
	await page.goto('nope');
	await expect(page.getByRole('heading', { level: 1 })).toHaveText('This page doesn’t exist');
	await page.getByRole('link', { name: 'Go to the home page' }).click();
	await expect(page.getByRole('heading', { level: 1 })).toContainText('Click a server');
});

for (const colorScheme of ['light', 'dark'] as const)
	for (const width of [390, 1440])
		test(`accessible and never wider than the screen: ${colorScheme}, ${width}`, async ({ page }) => {
			await page.emulateMedia({ colorScheme, reducedMotion: 'reduce' });
			await page.setViewportSize({ width, height: 900 });
			expect((await new AxeBuilder({ page }).analyze()).violations).toEqual([]);
			await page.getByRole('button', { name: 'Blog ubuntu' }).click();
			expect((await new AxeBuilder({ page }).analyze()).violations).toEqual([]);
			expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBe(width);
		});
