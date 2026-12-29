class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 4babd0db918e9b120242b21d4169dc341e926964
  version "0.28.14"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.14/shoal-v0.28.14-macos-arm64-app.tar.gz"
      sha256 "a02370c5c8c73bdd20925f03d40d060cca932a1984951770561915d6a7be04a8"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.14/shoal-v0.28.14-macos-x86_64-app.tar.gz"
      sha256 "9ecafda78276f8dbdcbe216f2d82ebca7e1e3988f472272babbdd601f6e9397f"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.14/shoal-v0.28.14-linux-arm64"
      sha256 "f024cc79dd6b6c38533963d507e8e830ed07163568c72ef50e30d0812e1c6bc4"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.14/shoal-v0.28.14-linux-x86_64"
      sha256 "6b936f3e126f6bf025cbde8b00d08a14b03a7e4d1eb6b24bbf3c33a7cf0b15c2"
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
