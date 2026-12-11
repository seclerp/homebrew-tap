# seclerp/tap

Homebrew tap for [kbox](https://github.com/seclerp/kbox), a desktop workbench for Kotlin compiler development.

> The tap and kbox are private for now. `brew install` works once both repositories are public.

## Install

```
brew install seclerp/tap/kbox
```

No JVM is installed silently: kbox reuses an existing Java 21 (`JAVA_HOME`, Homebrew's `openjdk@21`, `java` on `PATH`, or `/usr/libexec/java_home -v 21`) and suggests `brew install openjdk@21` when none is found. Node.js is optional — install it (`brew install node`) only to run generated JavaScript.

## Maintenance

Bump the formula to a released kbox tag:

```
scripts/bump.sh vX.Y.Z
```

The script downloads the macOS release archives, computes their sha256 checksums, and updates `Formula/kbox.rb`. Commit and push the result.

## Documentation

`brew help`, `man brew` or [Homebrew's documentation](https://docs.brew.sh).
