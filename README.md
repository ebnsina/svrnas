# Svrnas

**[ebnsina.github.io/svrnas](https://ebnsina.github.io/svrnas/)**

A tiny Mac top bar app for people who use the Rex terminal: save your servers once, click one, and you're logged in.

## Features

- Search and connect from the top bar: type a few letters, press Enter.
- Log in with a password or an SSH key. Choose a key file, or paste a key and it's saved as one in `~/.ssh`.
- Passwords stay in the macOS Keychain, never in a file, a command or the terminal.
- A server whose identity has changed is refused, with a warning in the tab.
- Under 1 MB to download, with no third-party libraries.

## Getting started

Needs macOS 14 or later and [Rex](https://www.superlogical.com/rex/docs/installation).

1. [Download Svrnas.zip](https://github.com/ebnsina/svrnas/releases/latest/download/Svrnas.zip), for Apple silicon and Intel, and unzip it.
2. Drag Svrnas to Applications and open it.
3. macOS blocks it the first time, because the app isn't registered with Apple. Click Done, then go to System Settings → Privacy & Security and click **Open Anyway**.

To start it at login, add it in System Settings → General → Login Items.

Or build it yourself, with Xcode. This also copies it to `/Applications` and opens it:

```sh
git clone https://github.com/ebnsina/svrnas && svrnas/scripts/build.sh --install
```

To have Rex jump straight to a server's tab, turn on Remote Control in Rex under Settings → General.

## Usage

Click the little server in the top bar. The settings menu (the gear) chooses where Svrnas lives: the top bar, the Dock, or both. **+** (or Command-N) adds a server, the pencil edits or deletes one, and the arrow keys and Enter connect.

A click goes to the first of these that fits:

1. The place where that server is already connected.
2. A pane waiting at its prompt in the tab on screen, starting with the one you're in. Anything half-typed there is cleared.
3. A new tab. Logging out closes it; a failed connection keeps it open so you can read why.

Good to know:

- The first connection to a server trusts it automatically.
- Password logins ignore `~/.ssh/config`; key logins use it.
- Password logins don't support one-time codes.
- macOS may ask again for Keychain access after an update.

## Development

```sh
swift test          # all tests
scripts/build.sh    # builds dist/Svrnas.app
scripts/icon/build.sh    # redraws AppIcon.icns after changing the mascot
```

- `Sources/SvrnasCore`: servers, storage, the ssh command and Rex.
- `site`: the website (SvelteKit). `pnpm dev`, `pnpm check` and `pnpm test` run it; pushing to `main` publishes it.
- `Sources/Svrnas`: the top bar panel and the Dock window.

Built by Ebn Sina.
