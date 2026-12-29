import AxeBuilder from '@axe-core/playwright';
import { expect, test } from '@playwright/test';

test.beforeEach(async ({ page }) => {
	await page.goto('./');
	await page.locator('html[data-ready]').waitFor();
});

test('a click goes where the app would take it', async ({ page }) => {
	const demo = page.getByRole('group', { name: 'Try Svrnas' });
	const server = (name: string) => demo.getByRole('listitem').getByRole('button', { name });
	const tabs = demo.locator('.tabs button');

	await server('Blog').click();
	await expect(demo.getByRole('status')).toContainText('logged in right there');
	await expect(tabs).toHaveText(['Blog']);

	await server('Database').click();
	await expect(demo.getByRole('status')).toContainText('opened a new tab');
	await expect(tabs).toHaveText(['Blog', 'Database']);

	await server('Blog').click();
	await expect(demo.getByRole('status')).toContainText('already connected');
	await expect(tabs).toHaveText(['Blog', 'Database']);
	await expect(tabs.first()).toHaveAttribute('aria-pressed', 'true');

	await demo.getByRole('button', { name: 'Log out' }).click();
	await expect(tabs).toHaveText(['zsh', 'Database']);
	await tabs.last().click();
	await demo.getByRole('button', { name: 'Log out' }).click();
	await expect(tabs).toHaveText(['zsh']);
});

test('the theme is remembered', async ({ page }) => {
	await page.getByRole('radio', { name: 'Dark' }).click();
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
	await expect(page.getByRole('heading', { level: 1 })).toContainText('Log in to your servers');
});

for (const colorScheme of ['light', 'dark'] as const)
	for (const width of [390, 1440])
		test(`accessible and never wider than the screen: ${colorScheme}, ${width}`, async ({ page }) => {
			await page.emulateMedia({ colorScheme, reducedMotion: 'reduce' });
			await page.setViewportSize({ width, height: 900 });
			await page.getByRole('listitem').getByRole('button', { name: 'Blog' }).click();
			expect((await new AxeBuilder({ page }).analyze()).violations).toEqual([]);
			expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBe(width);
		});
