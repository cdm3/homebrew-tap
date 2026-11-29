# Homebrew tap

```sh
brew tap cdm3/tap
brew install --cask greycard
brew install --cask creality-scan
```

Scheduled GitHub Actions (`.github/workflows/bump-*.yml`) check upstream every
6 hours and commit the new version + sha256, so `brew update && brew upgrade`
picks up new releases automatically.

`creality-scan` has no release API, so its bump script reads the version and
download URL from <https://www.creality.com/download>. Its pkg installs a root
helper (`/Library/Creality/RPCServer`) plus a passwordless-sudo rule for it.
