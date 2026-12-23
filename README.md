# seclerp/tap

Homebrew tap for [kbox](https://github.com/seclerp/kbox), a desktop workbench for Kotlin compiler development.

> The tap and kbox are private for now. `brew install` works once both repositories are public.

## Install

```
brew install seclerp/tap/kbox
```

No JVM is installed silently: kbox reuses an existing Java 21 (`JAVA_HOME`, Homebrew's `openjdk@21`, `java` on `PATH`, or `/usr/libexec/java_home -v 21`) and suggests `brew install openjdk@21` when none is found. Node.js is optional — install it (`brew install node`) only to run generated JavaScript.

The formula also installs `kbox-mcp`, the MCP server for AI agents, with kbox releases after 0.3.0. See [Use with AI agents](https://github.com/seclerp/kbox#use-with-ai-agents).

## Maintenance

The kbox release workflow bumps the formula automatically on every `vX.Y.Z` tag. To bump manually:

```
GITHUB_TOKEN=<token> scripts/bump.sh vX.Y.Z
```

The script downloads the macOS release archives, computes their sha256 checksums, and updates `Formula/kbox.rb`. Commit and push the result. `GITHUB_TOKEN` (any token that can read kbox releases) is required while kbox is private.

## Documentation

`brew help`, `man brew` or [Homebrew's documentation](https://docs.brew.sh).
