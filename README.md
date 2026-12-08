# Seqora for Homebrew

The Homebrew tap for [Seqora](https://seqora.dev/), a database client for PostgreSQL, MySQL, MariaDB and SQLite.

## Install

```bash
brew install ayushman-git/seqora/seqora
```

Seqora runs on Apple Silicon and Intel Macs with macOS 12 or later (releases up to 0.6.1 are Apple Silicon only). It is signed with a Developer ID and notarized by Apple, so it opens without Gatekeeper warnings.

The same command works with Homebrew on Linux (x86_64; Ubuntu 22.04, Debian 12 or newer). It installs the Seqora AppImage as `~/Applications/Seqora.AppImage` and adds Seqora to your desktop's application menu. Linux casks need a current Homebrew; run `brew update` first.

Use the full name above. Homebrew asks you to trust third-party taps before it loads them, and installing by full name trusts this cask for you. If you added the tap with `brew tap` instead, run `brew trust ayushman-git/seqora` once before `brew install seqora`.

## Updates

Seqora updates itself from inside the app, so `brew upgrade` leaves it alone. To update through Homebrew anyway:

```bash
brew upgrade --greedy seqora
```

## Uninstall

```bash
brew uninstall seqora
```

Add `--zap` to also delete Seqora's settings, saved connections and passwords, caches, and custom commands in `~/.seqora`. On a Mac, Homebrew cannot remove Keychain items, so the `com.seqora.app.metadata` key that encrypted the saved connections stays behind. It is useless once they are deleted, and you can remove it in Keychain Access.

## How this tap is maintained

- `Casks/seqora.rb` points at the signed DMG (macOS) and the AppImage (Linux) on `releases.seqora.dev` and pins their SHA-256s.
- **Bump cask** runs every three hours. When the release feed has a newer stable version, it checks the universal DMG and the amd64 AppImage against the release's `SHA256SUMS.txt`, installs and uninstalls the cask on an Apple Silicon runner, and commits the new version.
- **Test cask** installs and uninstalls the cask on Apple Silicon and on x86_64 Linux on every push and pull request, so the Linux side of a bump is tested by the push that publishes it.

GitHub disables scheduled workflows in a public repository after 60 days without activity. Each release's bump commit keeps the schedule on, but if Seqora goes 60 days without a release, **Bump cask** silently stops. After such a gap, check `gh workflow list -R ayushman-git/homebrew-seqora --all`; if **Bump cask** shows `disabled_inactivity`, run `gh workflow enable bump.yml -R ayushman-git/homebrew-seqora` and then `gh workflow run bump.yml -R ayushman-git/homebrew-seqora`.

Report problems with the app at [seqora.dev](https://seqora.dev/), and problems with the cask in this repository's issues.
