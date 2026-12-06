class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 018b2f7b6addc9c9459541c5660eaeb73ac90cad
  version "0.26.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.26.2/shoal-v0.26.2-macos-arm64-app.tar.gz"
      sha256 "7396f1fad91154cf38a7e858c9dccf6660b90a66e06e16454e41988be120587c"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.26.2/shoal-v0.26.2-macos-x86_64-app.tar.gz"
      sha256 "0453ee900947b867c1c4178993ee592eedcf60b5a61f6bd9b9f71b3c44d13a19"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.26.2/shoal-v0.26.2-linux-arm64"
      sha256 "2c18eede7e548cd265a4090f3bb7d8957772d263726d8e6cc5f9bcfa0d88ad17"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.26.2/shoal-v0.26.2-linux-x86_64"
      sha256 "9032c3aed2cc9a2f129a5a8b152ed6b4229e128b95cf4af0d6f5856144738bcf"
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
