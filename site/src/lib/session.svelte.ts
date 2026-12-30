/** The demo's pretend terminal. It picks where a click goes the way the app does. */
export const servers = [
	{ id: 'blog', name: 'Blog', user: 'ubuntu', address: 'blog.example.com', color: '#2f7fe6' },
	{ id: 'database', name: 'Database', user: 'admin', address: '10.0.0.12', color: '#8a56e2' },
	{ id: 'media', name: 'Media server', user: 'ubuntu', address: 'media.example.com', color: '#d9447f' },
	{ id: 'staging', name: 'Staging', user: 'deploy', address: 'staging.example.com', color: '#c4631a' }
];
export type Server = (typeof servers)[number];
type Tab = { id: number; server: Server | null; fromPrompt: boolean };

class Session {
	tabs = $state<Tab[]>([{ id: 0, server: null, fromPrompt: true }]);
	active = $state(0);
	note = $state('Click a server to log in.');
	/** Whether the panel hangs from the top bar. */
	open = $state(true);
	selected = $state(0);
	#query = $state('');
	#next = 1;

	get tab() {
		return this.tabs.find((tab) => tab.id === this.active)!;
	}

	get query() {
		return this.#query;
	}

	set query(value) {
		this.#query = value;
		this.selected = 0;
	}

	get results() {
		const words = this.#query.toLowerCase().split(/\s+/);
		return servers.filter(({ name, user, address }) =>
			words.every((word) => `${name} ${user}@${address}`.toLowerCase().includes(word))
		);
	}

	move(step: number) {
		this.selected = Math.max(0, Math.min(this.selected + step, this.results.length - 1));
	}

	connectSelected() {
		const server = this.results[this.selected];
		if (server) this.connect(server);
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

/** One for the whole page: the top bar, the panel and the terminal share it. */
export const session = new Session();
