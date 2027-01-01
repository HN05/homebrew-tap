class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: fc60e640b1d0c79c654787f68ff0730a55f6a924
  version "0.28.15"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.15/shoal-v0.28.15-macos-arm64-app.tar.gz"
      sha256 "ff681afd480dbb46e82ce59288c9f829e06552028c71a0d140a35d2b5d80b148"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.15/shoal-v0.28.15-macos-x86_64-app.tar.gz"
      sha256 "2ba92e8278ff464a9081f5b5533a6d5cf8769cc41e89370ff5fd80b9bee0350f"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.15/shoal-v0.28.15-linux-arm64"
      sha256 "fc6a987f8632e7a5d668a57165121423fa31077ad7f23f7a43b56bfac3d4c227"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.15/shoal-v0.28.15-linux-x86_64"
      sha256 "928ed7ac0bd199e9cb22be810d46d63ab0313b88627d6edf6839d8a0218da466"
    end
  end

  depends_on "fzf"
  depends_on "git"

  def install
    # macOS keeps privacy grants for an app bundle across upgrades, but for a
    # bare executable only at its versioned Cellar path.
    if OS.mac?
      libexec.install "Shoal.app"
      bin.install_symlink libexec/"Shoal.app/Contents/MacOS/shoal"
    else
      # Linux downloads the bare binary, staged under its release name.
      libexec.install Dir["shoal-v*"].fetch(0) => "shoal"
      (libexec/"shoal").chmod 0755
      bin.install_symlink libexec/"shoal"
    end
  end

  test do
    system "codesign", "--verify", "--strict", libexec/"Shoal.app" if OS.mac?
    assert_match "shoal", shell_output("#{bin}/shoal --version")
    assert_match "name: shoal", shell_output("#{bin}/shoal skill")
    ENV["HOME"] = testpath.to_s
    ENV.delete "SHOAL_SCOPE_TOKEN"
    system bin/"shoal", "skill", "install", "codex"
    installed = testpath/".agents/skills/shoal/SKILL.md"
    refute_predicate installed, :symlink?
    assert_equal shell_output("#{bin}/shoal skill"), installed.read
  end
end
