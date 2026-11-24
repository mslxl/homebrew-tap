# mslxl/homebrew-tap

Homebrew casks for [mslxl](https://github.com/mslxl)'s macOS apps.

## Install

```sh
brew install --cask mslxl/tap/<cask>
```

Homebrew taps `mslxl/tap` automatically and trusts only the named cask. If you
tap first and then install by short name, trust the cask explicitly:

```sh
brew tap mslxl/tap
brew trust --cask mslxl/tap/<cask>
brew install --cask <cask>
```

Available casks live in [`Casks/`](Casks).
