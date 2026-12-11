# seclerp/tap

Homebrew tap for [kbox](https://github.com/seclerp/kbox), a desktop workbench for Kotlin compiler development.

> The tap and kbox are private for now. `brew install` works once both repositories are public.

## Install

```
brew install seclerp/tap/kbox
```

Homebrew installs Java 21 (`openjdk@21`) automatically. Node.js (on `PATH`, or via `KBOX_NODE`) is needed only to run generated JavaScript.

## Maintenance

Bump the formula to a released kbox tag:

```
scripts/bump.sh vX.Y.Z
```

The script downloads the macOS release archives, computes their sha256 checksums, and updates `Formula/kbox.rb`. Commit and push the result.

## Documentation

`brew help`, `man brew` or [Homebrew's documentation](https://docs.brew.sh).
