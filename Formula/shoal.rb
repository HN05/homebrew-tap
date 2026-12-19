class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 6738be49df9b908d760432f44b526b94834cbe00
  version "0.28.8"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.8/shoal-v0.28.8-macos-arm64-app.tar.gz"
      sha256 "63835286ebe46118e9ff87876390d1dc6832eaa58f0a760d59e47a154e9f072b"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.8/shoal-v0.28.8-macos-x86_64-app.tar.gz"
      sha256 "32b23501d5ce95ab9eebc6b2c6f0f30bb0842ff08dd74811b32df5b730a626a6"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.8/shoal-v0.28.8-linux-arm64"
      sha256 "3a7774ea4e757a80f7f9cc19c3b69a5959f69e3a320155f1177ad708b6b43efd"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.8/shoal-v0.28.8-linux-x86_64"
      sha256 "8de16d6b401a8bd54b89a7fe229dce167d5304f9bca25e3b23d1244727ed5fbc"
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
