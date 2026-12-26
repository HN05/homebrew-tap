class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: f09c79c1d34f6647a8091e3cd36a313743b84cf6
  version "0.28.12"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.12/shoal-v0.28.12-macos-arm64-app.tar.gz"
      sha256 "4b3a084c4071101b8dc152c5ef9cfd04c0774a969bad1b41db2f7e39bea601e5"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.12/shoal-v0.28.12-macos-x86_64-app.tar.gz"
      sha256 "ee516256c975b5e69dc4098438d8fafdc7c226b0512ec16f5a377d3a48c336aa"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.12/shoal-v0.28.12-linux-arm64"
      sha256 "76f806497712751e3e0679d6f72d6bd321cc21a51fbf8deaaa053c89a0704469"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.12/shoal-v0.28.12-linux-x86_64"
      sha256 "3f211b54d8b7a58c2ba99146e9256570d8c2ab66a42eb6b60d2aa4876fb99ada"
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
