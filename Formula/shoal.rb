class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 8a5d46324d059e7d1fb6733d6cee2829e78462bb
  version "0.28.7"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.7/shoal-v0.28.7-macos-arm64-app.tar.gz"
      sha256 "450e74c73bab37127a75451d45356f9a87ce725480789907a34aaaa443204a14"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.7/shoal-v0.28.7-macos-x86_64-app.tar.gz"
      sha256 "8e3ee071c77b972c853e09b30797428a2da21c3d33e55dee6e36c38fea4b9eb7"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.7/shoal-v0.28.7-linux-arm64"
      sha256 "8d420a93a3aa8d9bc9fd85d60c96cdcd1bbf23afafa39e2a4a76cb54ad2c4cb0"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.7/shoal-v0.28.7-linux-x86_64"
      sha256 "f8ec97b6b927c7756bcaea02d2e030863343358a59ded34bd618959519d08424"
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
