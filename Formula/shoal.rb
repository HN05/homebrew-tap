class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 16fa212ca6e25d5ac55ed55a9109dd608f8cc7c6
  version "0.28.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.0/shoal-v0.28.0-macos-arm64-app.tar.gz"
      sha256 "0aa3dc2a5239fd1c872fc1359029ae351dff76dee501eba5701c53e7a7c7f0db"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.0/shoal-v0.28.0-macos-x86_64-app.tar.gz"
      sha256 "37069460c852769fccd2f0dbdabac6953388fe4619eedfce3cdc2312fb6bf344"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.0/shoal-v0.28.0-linux-arm64"
      sha256 "ac79b53cefd1040f0ae4540eacd58e0f3e7c836476ba05efaa40ec8833fae212"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.0/shoal-v0.28.0-linux-x86_64"
      sha256 "750787d0373b84a100c19275ca555ea24faf8df910f521e99d82ef294e69463f"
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
