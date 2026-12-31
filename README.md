# Honey Bun

Shared folders for Sona people, on Sona and on Windows. It works like Dropbox, OneDrive or Google Drive, but only people who are invited, or let in by an administrator, can join, and there are no public links. Made for screen readers first: everything works from the keyboard, and every control has a name.

## What it does

- Everybody has folders of their own, and can share each of them with other people. For each person you choose whether they can change files or only look.
- Invitations go by email, and people accept from the email: a link opens a page to accept or say no, and to make an account. The server sends the email, or your own mail program does.
- People can also sign up, in the app or on the web page of the server. An administrator says yes or no to each of them.
- On an iPhone, Honey Bun opens in Safari at the address of the server, with `/app/` at the end, and can be put on the Home Screen. For Android there is an app. Both are made for VoiceOver and TalkBack.
- A Honey Bun folder on your computer keeps itself up to date with the server, in both directions, also while the window is closed.
- Honey Bun says what others do, such as "Josh added song.mp3, in Music".
- Deleted files and earlier versions are kept for 30 days. When two people change the same file at once, both files are kept. Before many deletions it asks.
- Each shared folder can be kept on this computer, or only used in the window.

## Install

- Arch, Debian, Ubuntu, Fedora, NixOS and Sona: download `HoneyBun-Linux-Installer.sh` from the newest release, then run `bash HoneyBun-Linux-Installer.sh`. It installs Honey Bun with a menu entry, and asks for your password only if something is missing.
- Or, with Nix: `nix profile install -f https://github.com/sona-groop/honey-bun/archive/main.tar.gz` or `nix-build`, then `result/bin/honey-bun`.
- iPhone and iPad: in Safari, open the address of your server with `/app/` at the end. Choose Share, then Add to Home Screen.
- Android 10 and newer: install HoneyBun.apk from the newest release.
- Windows 10 and 11: run HoneyBun-Setup.exe from the newest release. It needs no administrator rights. It is not signed, so Windows may ask whether you trust it: choose More info, then Run anyway.

Press F1 in the app for the guide ([data/GUIDE.txt](data/GUIDE.txt)).

## The server

The files are kept on a server that one person runs for the group. [DEPLOY.md](DEPLOY.md) says how to run one on the internet. To try it, or for a home, choose "Set up Honey Bun on this computer" at the first start.

The person who runs the server can read the files on it, so use a server run by somebody you trust. Files are not encrypted on the server's disk by Honey Bun.

## For developers

- `honey_bun/server.py`: the server (Python and SQLite, no other libraries)
- `honey_bun/sync.py`: keeps the folder up to date
- `honey_bun/app.py`: the window (wxPython on both systems)
- `honey_bun/web/`: the phone version, which the server gives out
- `mobile/android/`: the Android app, which shows the phone version (`cd mobile/android && nix-shell sdk.nix --run ./build.sh`)
- Tests, inside `nix-shell`: `tests/run.sh`, `tests/window_test.sh first`, `tests/window_test.sh daily`, and for Windows `windows/build.sh` (in `nix-shell windows/shell.nix`), then `tests/windows_test.sh`

## License

Developers: Carol and Josh (jhdrummer3). Copyright (C) 2026 Carol and Josh (jhdrummer3). GNU Affero General Public License, version 3 or later. See [LICENSE](LICENSE).
