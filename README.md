<p align="center">
  <a href="https://rapira.rs/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="assets/rapira-homebrew-dark.png">
      <source media="(prefers-color-scheme: light)" srcset="assets/rapira-homebrew-light.png">
      <img src="assets/rapira-homebrew-light.png" alt="Fencer with a rapier drinking homebrew beer" width="400" />
    </picture>
  </a>
</p>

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

Both formulas install the `rapira` command and conflict with each other. To change between them, unlink the active formula and install or link the other formula:

```sh
brew unlink rapira
brew install rapira-rs/tap/rapira-php85
# Or, if rapira-php85 is already installed:
brew link rapira-php85
```

## Upgrade

Replace `rapira` with `rapira-php85` if you use the PHP 8.5 formula:

```sh
brew update
brew upgrade rapira
```

## Uninstall

Replace `rapira` with `rapira-php85` if you use the PHP 8.5 formula:

```sh
brew uninstall rapira
brew untap rapira-rs/tap
```
