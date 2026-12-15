class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 68a5a236249ce5631eb2570b4d2250ec7e44cd9f
  version "0.28.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.3/shoal-v0.28.3-macos-arm64-app.tar.gz"
      sha256 "1ba585db5c87a49fb145e6064afad7e968d1061a4a95520b31b1ee5a07689272"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.3/shoal-v0.28.3-macos-x86_64-app.tar.gz"
      sha256 "a6085652287275bcaafbf3f8107def7f0acf75081e5f767f081d1bbc22323c16"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.3/shoal-v0.28.3-linux-arm64"
      sha256 "1f77d8938b666b89a92b069049f388c612822df4004bc126aa6c94e75506a354"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.3/shoal-v0.28.3-linux-x86_64"
      sha256 "f357907da05620d778eb9116630d106afa804a9c9b4ade3347211518519bfafa"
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
