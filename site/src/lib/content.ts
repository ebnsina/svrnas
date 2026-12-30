/** The words the page, its search data and llms.txt share. */
export const site = {
	name: 'Svrnas',
	title: 'Svrnas: one-click SSH logins from the Mac top bar',
	description:
		'A tiny Mac app for the Rex terminal. Save your SSH servers once, click one in the top bar, and you’re logged in.',
	summary:
		'Svrnas is a tiny Mac top bar app that logs you in to your saved SSH servers in the Rex terminal, one click away.',
	url: 'https://ebnsina.github.io/svrnas/',
	repository: 'https://github.com/ebnsina/svrnas',
	rex: 'https://www.superlogical.com/rex/docs/installation',
	author: { name: 'Ebn Sina', url: 'https://github.com/ebnsina' },
	install: 'git clone https://github.com/ebnsina/svrnas && svrnas/scripts/build.sh --install'
};

export const steps = [
	{
		title: 'Save a server',
		text: 'Its address, a username, and a password or SSH key. You only do this once.'
	},
	{
		title: 'Click it',
		text: 'Open the smiling server in the top bar. Type a few letters if the list is long, then press Enter.'
	},
	{
		title: 'You’re in',
		text: 'Rex comes forward, already logged in. Log out and your own prompt is back.'
	}
];

export const features = [
	{
		icon: 'keychain',
		title: 'Passwords stay in the Keychain',
		text: 'They never go into a file, a command or your shell’s history.'
	},
	{
		icon: 'key',
		title: 'Password or SSH key',
		text: 'Choose a key file or paste a key, and it’s saved in your .ssh folder for you.'
	},
	{
		icon: 'shield',
		title: 'Stops at a changed server',
		text: 'If a server’s identity is not the one you met before, the login is refused.'
	},
	{
		icon: 'keyboard',
		title: 'All from the keyboard',
		text: 'Search, arrow keys and Enter. The search field is ready when the panel opens.'
	},
	{
		icon: 'dock',
		title: 'Top bar, Dock or both',
		text: 'It lives in the top bar. Prefer a normal window? Choose the Dock, or both.'
	},
	{
		icon: 'feather',
		title: 'About 1 MB',
		text: 'A native Swift app with no third-party libraries, no account and no tracking.'
	}
];

export const questions = [
	{
		value: 'cost',
		title: 'What does Svrnas cost?',
		text: 'Nothing. You build it on your own Mac from the source code on GitHub.'
	},
	{
		value: 'needs',
		title: 'What do I need to run it?',
		text: 'A Mac with macOS 14 or later, Xcode to build the app, and the Rex terminal. Other terminals don’t work with it.'
	},
	{
		value: 'passwords',
		title: 'Where are my passwords kept?',
		text: 'In the macOS Keychain on your Mac. When a server asks for the password, your Mac’s own ssh gets it from Svrnas, and it never shows in the terminal.'
	},
	{
		value: 'remote-control',
		title: 'Why does Rex need Remote Control on?',
		text: 'Rex only lets another app switch its tabs when Remote Control is on, under Settings, then General. Without it the login still opens, but you go to its tab yourself.'
	},
	{
		value: 'keychain-prompt',
		title: 'Why does my Mac ask for Keychain access after an update?',
		text: 'You build the app yourself, so macOS sees each new build as a new app. Choose Always Allow and it stops asking until the next update.'
	},
	{
		value: 'codes',
		title: 'Does it work with one-time codes?',
		text: 'Not with password logins. A server that also asks for a one-time code needs a login you type yourself.'
	}
];
