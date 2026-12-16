class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 8e117b932fa9127752d22a6925fe1ea2835f1351
  version "0.28.4"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.4/shoal-v0.28.4-macos-arm64-app.tar.gz"
      sha256 "27af2dee995500d022d6eea669caeaa3a3b7fa883c6f6b6ff9e1b08a1458e5a1"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.4/shoal-v0.28.4-macos-x86_64-app.tar.gz"
      sha256 "86f42005af5f27a97bde3a329b4b45c8c8b7360eb6b0028c1fde9713ee53c3da"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.4/shoal-v0.28.4-linux-arm64"
      sha256 "ada7975a1632b10c38e9f0c94f1237e41b816ef999323dc65f1e53f6f9f7f3d5"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.4/shoal-v0.28.4-linux-x86_64"
      sha256 "511477994d22d0ff8dbaa64799d9b31cb75fad9c9c0ff66a6b5547e47b884a64"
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
