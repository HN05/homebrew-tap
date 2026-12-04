class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: e2dd5cda7d0b1adb46ad71064814ac9250e69065
  version "0.26.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.26.1/shoal-v0.26.1-macos-arm64-app.tar.gz"
      sha256 "a0efa2ba7a541ad890d478e6239df97b5fd3f3707b2fa5f037c5d88afbe5c51f"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.26.1/shoal-v0.26.1-macos-x86_64-app.tar.gz"
      sha256 "84402da7ec58e474ee7b401dc7ea790fbb0c5675d8a74077224d62031839e733"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.26.1/shoal-v0.26.1-linux-arm64"
      sha256 "e74dc48e38f01899e2350140e90bd740519c687efa6da8f11ff2cc9cded4735b"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.26.1/shoal-v0.26.1-linux-x86_64"
      sha256 "dccc0a9e39e9b9d1c52513900cf656a0063857df01fa08e247a06fb0fdf1fef3"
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
