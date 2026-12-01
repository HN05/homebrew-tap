class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 23c4e08ab05bdf1f33cd000191f3a367454ac19c
  version "0.24.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.24.0/shoal-v0.24.0-macos-arm64-app.tar.gz"
      sha256 "559cab1ca2262258b7eddd8fa4dc481a44a88dcf8e259783db5220fbd5797d58"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.24.0/shoal-v0.24.0-macos-x86_64-app.tar.gz"
      sha256 "8ab9a45932c2915386087b1c53d664a09948f2307c11ea3bf5ab42418439f9d5"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.24.0/shoal-v0.24.0-linux-arm64"
      sha256 "0dec4463740cc6799ab0d506b417a23523666086b8a667d2193a820f46f4082c"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.24.0/shoal-v0.24.0-linux-x86_64"
      sha256 "46186b6d4cd1263063368ef95970468d8644982578eb799f9444f15e13287c0c"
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
