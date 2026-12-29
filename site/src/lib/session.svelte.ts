/** The demo's pretend terminal. It picks where a click goes the way the app does. */
export const servers = [
	{ id: 'blog', name: 'Blog', user: 'ubuntu', address: 'blog.example.com', color: '#2f7fe6' },
	{ id: 'database', name: 'Database', user: 'admin', address: '10.0.0.12', color: '#8a56e2' },
	{ id: 'media', name: 'Media server', user: 'ubuntu', address: 'media.example.com', color: '#d9447f' },
	{ id: 'staging', name: 'Staging', user: 'deploy', address: 'staging.example.com', color: '#c4631a' }
];
export type Server = (typeof servers)[number];
type Tab = { id: number; server: Server | null; fromPrompt: boolean };

export class Session {
	tabs = $state<Tab[]>([{ id: 0, server: null, fromPrompt: true }]);
	active = $state(0);
	note = $state('Click a server to log in.');
	#next = 1;

	get tab() {
		return this.tabs.find((tab) => tab.id === this.active)!;
	}

	connect(server: Server) {
		const open = this.tabs.find((tab) => tab.server?.id === server.id);
		if (open) {
			this.active = open.id;
			this.note = `${server.name} is already connected, so you’re back where it’s open.`;
		} else if (!this.tab.server) {
			this.tab.server = server;
			this.note = 'Your prompt was free, so it logged in right there.';
		} else {
			this.active = this.#next++;
			this.tabs.push({ id: this.active, server, fromPrompt: false });
			this.note = 'This prompt was busy, so it opened a new tab.';
		}
	}

	logOut() {
		const { tab } = this;
		const name = tab.server?.name;
		if (tab.fromPrompt) {
			tab.server = null;
			this.note = `Logged out of ${name}. Your own prompt is back.`;
		} else {
			this.tabs = this.tabs.filter(({ id }) => id !== tab.id);
			this.active = this.tabs[0].id;
			this.note = `Logged out of ${name}, so its tab closed.`;
		}
	}
}
