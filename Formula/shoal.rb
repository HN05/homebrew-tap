class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 8cedb3a8eeb25295501b587d965266ff904a9657
  version "0.27.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.27.2/shoal-v0.27.2-macos-arm64-app.tar.gz"
      sha256 "b327aab8c2998c21fec91fbf198a9b9cd2371c48b67e6db37167c618f8dbe419"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.27.2/shoal-v0.27.2-macos-x86_64-app.tar.gz"
      sha256 "281a6f42e6ff6ee202e166579f2e337e958cec39cebadbf87215315ca89567ea"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.27.2/shoal-v0.27.2-linux-arm64"
      sha256 "43b5411e3f73bed5d9c10d1a2da3a0a87ac54b1ca0e52720c56e9b0821f33b2d"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.27.2/shoal-v0.27.2-linux-x86_64"
      sha256 "700a2c67cd57832bd933593a37cf70887dd791832015bbc5862493554e2974d4"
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
