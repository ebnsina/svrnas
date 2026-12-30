# Svrnas

Mac top bar app (Swift, SwiftUI in an NSPopover): click a saved server, get logged in in Rex.

- Test: `swift test`. Build: `scripts/build.sh`; add `--install` to replace the copy in `/Applications`.
- Release: raise both versions in `Info.plist`, add the changelog section, merge, then push the tag `v<version>`; `.github/workflows/release.yml` builds and publishes `Svrnas.zip`, which the website links to.
- `SvrnasCore` holds all logic and is tested; `Svrnas` is only the panel. No third-party packages.
- Native app: system font and controls, not Sina UI.

## Gotchas

- The program has three jobs. With `SVRNAS_SERVER_ID` set, `main.swift` prints that server's password for ssh (`SSH_ASKPASS`) and exits. As `Svrnas connect <id>`, typed into a free pane, it becomes a small shell that runs that server's ssh and explains a failure. Otherwise it is the app.
- Rex saves `--env` values with the tab, so pass only the server id, never a password.
- The password is only given when the parent process is `/usr/bin/ssh` with exactly `SSHCommand.arguments(for:)`, so ssh must stay the direct parent and get no extra options. Someone who can edit `servers.json` can still point a server elsewhere.
- `SSH_ASKPASS_REQUIRE=force` sends every ssh question to the app. Only password questions are answered.
- The app is signed ad hoc, so the Keychain sees each rebuild as a new app and may ask for access again.
- An unreadable `~/Library/Application Support/Svrnas/servers.json` blocks saving on purpose, so it is never overwritten.
- `mainMenu()` must stay even when no menu shows: Command-V stops working without it.
- `rex focus` and `rex window new` change the tab on Rex's server only. The window on screen moves through the `session.select` client action, which needs Remote Control on in Rex.
- Only a pane whose foreground program is a login shell (`-zsh`) is typed into. Keep that strict: typing into anything else sends text to a running program.
- `Mascot.swift` draws every icon. After changing it, run `scripts/icon/build.sh` and commit `AppIcon.icns`.
- The top bar panel and the Dock window share one `PanelModel`.
- `site/` is the landing page, published to GitHub Pages from `main` by `.github/workflows/site.yml`. Its words are in `site/src/lib/content.ts` (also the source of `llms.txt`); update them with every user-facing change. `Character.svelte` copies the shapes in `Mascot.swift`, and the white server is the only mascot, everywhere; `icon.png` is the app icon at 512 px. A removed or added package needs the dev server restarted. It has its own look, not Sina UI (the user’s choice): two colors and one change between them (a mint first screen and footer, dark forest green for everything between, `--mint` and `--forest` in `app.css`, no light/dark switch), Anton, Archivo and Geist Mono, no gradients, shadows or cards, and plenty of motion (`motion.ts`), all of it off under reduced motion. `static/{list,form}.png` are real screenshots of the app with made-up servers; retake them when the panel changes.
- The repo is public: no real server names, addresses or customer names in tests, docs or sample data.
- `PastedKey` never replaces a file in `~/.ssh`, and deleting a server leaves its key file, since other tools may use it.
- Never use `Binding($optional)` for a view that closes by setting that optional to nil: SwiftUI reads it once more and the app crashes. See `PanelView.binding(to:)`.
