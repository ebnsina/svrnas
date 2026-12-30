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
		title: 'Your prompt is free',
		text: 'It logs in right there. Log out and your own prompt is back.'
	},
	{
		title: 'Your prompt is busy',
		text: 'It opens a new tab, so nothing you’re running is touched.'
	},
	{
		title: 'You’re already logged in',
		text: 'It takes you back to that tab instead of opening another.'
	}
];

export const keys = {
	title: 'Paste a key, forget the file',
	text: 'Paste a private key and Svrnas checks it, then saves it in your .ssh folder where only you can read it. Already have a key file, or just a password? Those work too.'
};

export const safety = {
	title: 'It stops when something’s off',
	text: 'If a server isn’t the one you met before, the login is refused and your password is never sent. Passwords live in the macOS Keychain, never in a file, a command or your shell’s history.'
};

export const features = [
	{
		icon: 'keyboard',
		title: 'All from the keyboard',
		text: 'Type a few letters, press Enter. The search field is ready when the panel opens.'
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
