import { defineConfig } from '@playwright/test';

// Tests the site in its folder, as GitHub Pages serves it.
export default defineConfig({
	testDir: 'tests',
	fullyParallel: true,
	timeout: 15_000,
	use: { baseURL: 'http://localhost:4527/svrnas/', channel: 'chrome', launchOptions: { timeout: 15_000 } },
	webServer: {
		command: 'pnpm build && pnpm preview --port 4527 --strictPort',
		url: 'http://localhost:4527/svrnas/',
		env: { BASE_PATH: '/svrnas' },
		reuseExistingServer: false
	}
});
