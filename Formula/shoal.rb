class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 1601bbc7c02c9c81fd933e082557218c842d20d0
  version "0.28.11"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.11/shoal-v0.28.11-macos-arm64-app.tar.gz"
      sha256 "cab2b16016c73b2fc596e41351706772b31cd1296282820d42e940ed8a77f75d"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.11/shoal-v0.28.11-macos-x86_64-app.tar.gz"
      sha256 "de22ef5ea239b157234cc7fb8f55fa7eafc3dd1495323d689b913bb9e9de73e3"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.11/shoal-v0.28.11-linux-arm64"
      sha256 "8980f56a7396b9e95bf8bbc52295822cd5a9937bd92161df8aa6340f1ce345ac"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.11/shoal-v0.28.11-linux-x86_64"
      sha256 "9af7298a2343c08cdba6b25fc80a0d5f191c6021540970094de1b5695a84b3d3"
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
