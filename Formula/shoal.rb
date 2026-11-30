class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 19e8dcad956ec5002a9bf857f78cc41ad6614c35
  version "0.23.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.23.1/shoal-v0.23.1-macos-arm64-app.tar.gz"
      sha256 "c5aaa349b9c5f9987384e8483aff8f7c3f4603b7a292fb3553babc8adcef726f"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.23.1/shoal-v0.23.1-macos-x86_64-app.tar.gz"
      sha256 "64cf65a34a487451b89719e3d21acdc55ef13cde4462e662c77c72fc038f045d"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.23.1/shoal-v0.23.1-linux-arm64"
      sha256 "37dccd5164550e43a52cd3c7307b4eb275bf663a3abf63060517236891dbee6b"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.23.1/shoal-v0.23.1-linux-x86_64"
      sha256 "057bcb1aa7183bf69acbdff2b9447e57184fa100a5260bbd9ce7c3056582ca2f"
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
