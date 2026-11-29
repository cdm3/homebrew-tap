# Homebrew tap

```sh
brew tap cdm3/tap
brew install --cask greycard
```

A scheduled GitHub Action (`.github/workflows/bump-greycard.yml`) checks
upstream every 6 hours and commits the new version + sha256, so
`brew update && brew upgrade` picks up new greycard releases automatically.
