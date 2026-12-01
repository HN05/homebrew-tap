class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 89404139b939cf0c23d62fb0db6bae16490729a2
  version "0.24.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.24.1/shoal-v0.24.1-macos-arm64-app.tar.gz"
      sha256 "49467d1b21ee206f39dc63adbb1c073cd5f4c21e58ed2d6f9dafa346f779c02e"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.24.1/shoal-v0.24.1-macos-x86_64-app.tar.gz"
      sha256 "183e3aaca0a40e56d003ea3ea1a8fe00b28a0c326df227603d271f28b75026ad"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.24.1/shoal-v0.24.1-linux-arm64"
      sha256 "59fd5b8d9d79e0981417fa4a546fc85f89927c145b9a8dce5ba4b35cb1503e77"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.24.1/shoal-v0.24.1-linux-x86_64"
      sha256 "06b56a9e823544980cb498d5d24422a5b2af654ac66318514a212ed1315179d0"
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
