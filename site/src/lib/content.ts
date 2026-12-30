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
	download: 'https://github.com/ebnsina/svrnas/releases/latest/download/Svrnas.zip',
	/** For people who would rather build it. */
	install: 'git clone https://github.com/ebnsina/svrnas && svrnas/scripts/build.sh --install'
};

export const facts = [
	{
		title: 'Where it opens',
		lead: 'If your prompt is free, it logs in right there.',
		text: 'If it’s busy, you get a new tab. If you’re already logged in, you’re taken back to that tab.'
	},
	{
		title: 'Passwords',
		lead: 'They stay in your Mac’s Keychain.',
		text: 'Never in a file, a command or your shell’s history.'
	},
	{
		title: 'Keys',
		lead: 'Paste one, and it’s saved as a file only you can read.',
		text: 'Or choose a key file you already have.'
	},
	{
		title: 'Strangers',
		lead: 'If a server isn’t the one you met before, the login is refused.',
		text: 'Your password is never sent.'
	},
	{
		title: 'Size',
		lead: 'Under 1 MB to download.',
		text: 'It lives in the top bar, the Dock or both. No account, no tracking, no third-party code.'
	}
];

export const questions = [
	{
		value: 'cost',
		title: 'What does Svrnas cost?',
		text: 'Nothing. Download it and use it. The source code is on GitHub.'
	},
	{
		value: 'needs',
		title: 'What do I need to run it?',
		text: 'A Mac with macOS 14 or later, Apple silicon or Intel, and the Rex terminal. Other terminals don’t work with it.'
	},
	{
		value: 'warning',
		title: 'Why does my Mac block it the first time?',
		text: 'Apple only checks apps whose makers pay for a yearly registration, and Svrnas isn’t registered yet. If you’d rather not allow it, you can read the source code and build the app yourself.'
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
		text: 'Svrnas isn’t registered with Apple, so macOS sees each new version as a new app. Choose Always Allow and it stops asking until the next update.'
	},
	{
		value: 'codes',
		title: 'Does it work with one-time codes?',
		text: 'Not with password logins. A server that also asks for a one-time code needs a login you type yourself.'
	}
];
