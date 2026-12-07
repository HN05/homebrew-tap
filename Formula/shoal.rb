class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: dd7640a43d8aff46b45c76b6eab6effed7afb3f4
  version "0.27.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.27.1/shoal-v0.27.1-macos-arm64-app.tar.gz"
      sha256 "04bc2b1e06f4d5b1a8f8b8204693e265e2fe34e392156c758a2bb3c638f977db"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.27.1/shoal-v0.27.1-macos-x86_64-app.tar.gz"
      sha256 "49cdfc26b23efcb3593366f822c6ec5430505c1fe3e9f00ea4e8a8d390283a5c"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.27.1/shoal-v0.27.1-linux-arm64"
      sha256 "901110237e12f3a9dbc5775f3b32001b15f715b7a4e5c45f79995145f43e3eeb"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.27.1/shoal-v0.27.1-linux-x86_64"
      sha256 "b2a56dea136993a4272cdf8493df5e76d1fa9c44b3edb4a6fca5eaca05352df4"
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
