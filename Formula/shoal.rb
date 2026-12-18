class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 5aeaf3b6e5edcd6c171da17e87a7542424542d8e
  version "0.28.6"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.6/shoal-v0.28.6-macos-arm64-app.tar.gz"
      sha256 "15f03fbc0b9a3b587575d517a4b53fc18c43b58053e99c2b3f3b90a6773c6456"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.6/shoal-v0.28.6-macos-x86_64-app.tar.gz"
      sha256 "bc83c261f09d87856eaf3ab1f78a4ce0964a536ffe8b81a0ca707e43c061726a"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.6/shoal-v0.28.6-linux-arm64"
      sha256 "28a142a3e6a1eb55b0877b94b6eda646b80227bb5d2dc180aaaaef25c31327be"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.6/shoal-v0.28.6-linux-x86_64"
      sha256 "27b7504e90431a4ae4e60e005d25d33019a5222b5597d8ee3d9a6414adf2c505"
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
