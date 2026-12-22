class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 34a54c2850b910ff33f755b4b23fa652d3a863a6
  version "0.28.10"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.10/shoal-v0.28.10-macos-arm64-app.tar.gz"
      sha256 "079f942f08349ccc7b4664045fb99e8773bf188fc9e75f0a3381edc045b54b61"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.10/shoal-v0.28.10-macos-x86_64-app.tar.gz"
      sha256 "25d86c10ebce74ddbba10a8b58859ae4718b6dd1613e6af93f38756f3b2c4489"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.10/shoal-v0.28.10-linux-arm64"
      sha256 "e1ad87d0d7dc15f85ab2679a1a37e5ab03d6ba21b927d7665615ec3b62a015ae"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.10/shoal-v0.28.10-linux-x86_64"
      sha256 "4d0a677fd2148eac99108b4da61f4540b480c35495609ab87922c5828ced6e6c"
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
