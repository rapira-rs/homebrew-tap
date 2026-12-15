# Homebrew Tap for Rapira

Official Homebrew tap for [Rapira](https://rapira.rs/), a post-modern PHP application server with embedded ZTS PHP.

## Supported Platforms

- macOS on Apple Silicon (`arm64`)
- Linux (`x86_64` and `arm64`)

## Install

Install Rapira with embedded ZTS PHP 8.6 (default):

```sh
brew install rapira-rs/tap/rapira
```

Install Rapira with embedded ZTS PHP 8.5 instead:

```sh
brew install rapira-rs/tap/rapira-php85
```

Both formulas install the `rapira` command and conflict with each other. To change between them, unlink or uninstall the active formula first:

```sh
brew unlink rapira
brew install rapira-rs/tap/rapira-php85
```

## Upgrade

```sh
brew update
brew upgrade rapira
```

## Uninstall

```sh
brew uninstall rapira
brew untap rapira-rs/tap
```
