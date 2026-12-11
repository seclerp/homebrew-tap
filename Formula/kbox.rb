class Kbox < Formula
  desc "Desktop workbench for Kotlin compiler development"
  homepage "https://github.com/seclerp/kbox"
  version "0.1.0"
  license "MIT"
  depends_on :macos
  depends_on "openjdk@21"

  on_macos do
    on_arm do
      url "https://github.com/seclerp/kbox/releases/download/v#{version}/kbox-v#{version}-aarch64-apple-darwin.zip"
      # sha256 filled in by scripts/bump.sh at the first release
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
    on_intel do
      url "https://github.com/seclerp/kbox/releases/download/v#{version}/kbox-v#{version}-x86_64-apple-darwin.zip"
      # sha256 filled in by scripts/bump.sh at the first release
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
  end

  def install
    # The release archive contains a macOS app bundle: the CLI binary under
    # Contents/MacOS and the Kotlin session-runner distribution under
    # Contents/Resources. kbox resolves the runner relative to its own
    # executable (<exe_dir>/session-runner/bin), which this layout satisfies.
    libexec.install "kbox.app/Contents/MacOS/kbox"
    libexec.install "kbox.app/Contents/Resources/session-runner"
    chmod 0755, libexec/"kbox"
    chmod 0755, libexec/"session-runner/bin/kbox-session-runner"

    # openjdk@21 is keg-only, so the Gradle-generated runner script cannot
    # find it on PATH. Export JAVA_HOME to it before launching kbox.
    java_home = formula_opt_prefix("openjdk@21")/"libexec/openjdk.jdk/Contents/Home"
    (bin/"kbox").write_env_script libexec/"kbox", JAVA_HOME: java_home
  end

  def caveats
    <<~EOS
      kbox downloads Kotlin compiler releases on first use; set KBOX_COMPILERS_DIR
      to change where they are stored. Node.js (on PATH, or via KBOX_NODE) is
      needed to run generated JavaScript.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kbox --version")
  end
end
