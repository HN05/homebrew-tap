class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: db6d81eddc4e6a280346d0479872983b0719944f
  version "0.22.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.22.2/shoal-v0.22.2-macos-arm64-app.tar.gz"
      sha256 "472e7aabae7536d35eea237e9c75b7f72b9f8a8eb1e9acaaa4ae61921f06c1c0"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.22.2/shoal-v0.22.2-macos-x86_64-app.tar.gz"
      sha256 "abe0336e57903137bb294851da8e83b7fa37c51c118bf6c2964c0d099957fa75"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.22.2/shoal-v0.22.2-linux-arm64"
      sha256 "d1ddc3f03534b229df3b0bbcc5ff6c31fb41e301dbdeccf5b7a24838e41f4adb"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.22.2/shoal-v0.22.2-linux-x86_64"
      sha256 "87ed2a38380493c3c1e0bb695d1ee4cce6b1345b255af6a40dcc0b4226c64f6c"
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
