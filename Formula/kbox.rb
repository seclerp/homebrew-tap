class Kbox < Formula
  desc "Desktop workbench for Kotlin compiler development"
  homepage "https://github.com/seclerp/kbox"
  url "https://github.com/seclerp/kbox/archive/refs/tags/v0.1.3.tar.gz"
  # Source-fallback sha256 (see comment below); filled in by scripts/bump.sh
  sha256 "30675db1f9abf03d5c76a471690ed590476b56743d539eaf5c1161d9bf6c9754"
  license "MIT"
  depends_on :macos

  # The URL above is a source fallback so the formula stays valid on every
  # platform readall simulates; the macOS release archives below override it
  # on install, and the macos requirement refuses installs elsewhere anyway.

  on_macos do
    on_arm do
      url "https://github.com/seclerp/kbox/releases/download/v0.1.3/kbox-v0.1.3-aarch64-apple-darwin.zip"
      # sha256 filled in by scripts/bump.sh at the first release
      sha256 "ab65b768bf99a97cbac4f2d61a43f64a37670757cd0e56e26c5592bae19061ec"
    end
    on_intel do
      url "https://github.com/seclerp/kbox/releases/download/v0.1.3/kbox-v0.1.3-x86_64-apple-darwin.zip"
      # sha256 filled in by scripts/bump.sh at the first release
      sha256 "4315668953e75de29b47f60c1497a70c71bd5bdc0dcc3144eaf20a685ac844da"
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
    (bin/"kbox").write <<~EOS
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

      exec "#{app}/Contents/MacOS/kbox" "$@"
    EOS
    chmod 0755, bin/"kbox"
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
    assert_path_exists libexec/"kbox.app/Contents/Resources/kbox.icns"
  end
end
