class Kbox < Formula
  desc "Desktop workbench for Kotlin compiler development"
  homepage "https://github.com/seclerp/kbox"
  url "https://github.com/seclerp/kbox/archive/refs/tags/v0.4.0.tar.gz"
  # Source-fallback sha256 (see comment below); filled in by scripts/bump.sh
  sha256 "02de83214bdb38b689dee8b1a3eb11bc942bfa044babcb51da98c75615c054d4"
  license "MIT"
  depends_on :macos

  # The URL above is a source fallback so the formula stays valid on every
  # platform readall simulates; the macOS release archives below override it
  # on install, and the macos requirement refuses installs elsewhere anyway.

  on_macos do
    on_arm do
      url "https://github.com/seclerp/kbox/releases/download/v0.4.0/kbox-v0.4.0-aarch64-apple-darwin.zip"
      # sha256 filled in by scripts/bump.sh at the first release
      sha256 "e164c4d68ef13683f974a54db6dec67f94327872fc7915679f872acdf0c6fcc3"
    end
    on_intel do
      url "https://github.com/seclerp/kbox/releases/download/v0.4.0/kbox-v0.4.0-x86_64-apple-darwin.zip"
      # sha256 filled in by scripts/bump.sh at the first release
      sha256 "6180a9307e5ed7b8e0de387b731b5827dd15f9625f0af05a7180d1b3cb67d439"
    end
  end

  def install
    # The release archive contains a macOS app bundle: the CLI binary under
    # Contents/MacOS, and the Kotlin session-runner distribution and the app
    # icon under Contents/Resources. kbox.app is the archive's only top-level
    # entry, so Homebrew stages from inside it; rebuild the bundle under
    # libexec. macOS reads the Dock icon from the bundle's Info.plist and
    # Resources/kbox.icns, so the whole bundle is kept. kbox resolves the
    # runner relative to its own executable
    # (<exe_dir>/../Resources/session-runner/bin), which this layout satisfies.
    app = libexec/"kbox.app"
    app.install "Contents"
    chmod 0755, app/"Contents/MacOS/kbox"
    chmod 0755, app/"Contents/Resources/session-runner/bin/kbox-session-runner"

    # Java 21 is deliberately not a hard dependency: most kbox users already
    # have a JVM, and Homebrew has no way to prompt for optional dependencies.
    # The launcher below reuses an existing JVM when it can find one and only
    # suggests installing openjdk@21 when it cannot.
    write_launcher(app, "kbox")

    # The MCP server for AI agents. Releases up to 0.3.0 don't contain it.
    return unless (app/"Contents/MacOS/kbox-mcp").exist?

    chmod 0755, app/"Contents/MacOS/kbox-mcp"
    write_launcher(app, "kbox-mcp")
  end

  # Writes bin/<name>, which starts the bundle's <name> binary. Hints go to
  # stderr: the stdout of kbox-mcp carries the MCP protocol.
  def write_launcher(app, name)
    (bin/name).write <<~EOS
      #!/bin/bash
      # kbox launcher: point the session runner at a Java 21+ JVM when the
      # user has one, and hint how to get one when they do not.
      if [ -z "${JAVA_HOME:-}" ]; then
        brew_jdk="#{formula_opt_prefix("openjdk@21")}/libexec/openjdk.jdk/Contents/Home"
        if [ -d "$brew_jdk" ]; then
          export JAVA_HOME="$brew_jdk"
        elif command -v java >/dev/null 2>&1; then
          : # the Gradle-generated runner script finds java on PATH
        elif jh="$(/usr/libexec/java_home -v 21 2>/dev/null)"; then
          export JAVA_HOME="$jh"
        fi
      fi

      if [ -z "${JAVA_HOME:-}" ] && ! command -v java >/dev/null 2>&1; then
        echo "warning: kbox needs Java 21 for its Kotlin compiler runner; none was found." >&2
        echo "warning: install one with: brew install openjdk@21" >&2
      fi

      exec "#{app}/Contents/MacOS/#{name}" "$@"
    EOS
    chmod 0755, bin/name
  end

  def caveats
    <<~EOS
      kbox needs Java 21 for its Kotlin compiler runner. It is NOT installed
      automatically. kbox reuses an existing JVM: JAVA_HOME, Homebrew's
      openjdk@21, java on PATH, or /usr/libexec/java_home -v 21. Install one
      if needed:

        brew install openjdk@21

      Node.js is optional (needed only to run generated JavaScript):

        brew install node

      kbox downloads Kotlin compiler releases on first use; set
      KBOX_COMPILERS_DIR to change where they are stored.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kbox --version")
    assert_match version.to_s, shell_output("#{bin}/kbox-mcp --version") if (bin/"kbox-mcp").exist?
    assert_path_exists libexec/"kbox.app/Contents/Resources/kbox.icns"
  end
end
