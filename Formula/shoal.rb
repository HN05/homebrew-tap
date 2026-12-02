class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 1c6a372151a7c81508ce47c4cf85a4c8df54d805
  version "0.25.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.25.0/shoal-v0.25.0-macos-arm64-app.tar.gz"
      sha256 "8b50cbd38d819568f847665cc3c83d29a0ced2b8642d42a8638030b3996c3838"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.25.0/shoal-v0.25.0-macos-x86_64-app.tar.gz"
      sha256 "7e974169241a0cf585d9d9b3a7dcebbb9d4d2b12fac8626cbfda2f8a6d9bfe5e"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.25.0/shoal-v0.25.0-linux-arm64"
      sha256 "3059ef430986a277062d295bd4d587b625a9a1fd0e75ef23774baf13fde095ce"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.25.0/shoal-v0.25.0-linux-x86_64"
      sha256 "c28d39bac438981e5f3d7f433ba24b836a99a98417118d79a052ad889653f477"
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
