class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 7740efa27bb14681d120976b8e10830315ad8669
  version "0.28.1"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.1/shoal-v0.28.1-macos-arm64-app.tar.gz"
      sha256 "dcf57687802d9df97c1ea24048ee239244653ad27e234e016d83a05d99e6d7ea"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.1/shoal-v0.28.1-macos-x86_64-app.tar.gz"
      sha256 "284301c998e12931c1836b7712d0266bbba4db4bb1b2f4bc84df16a2b94894fc"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.1/shoal-v0.28.1-linux-arm64"
      sha256 "0ea8ccf954918ade22256171bc959381ee3c337d75a4a912ad8fb0ed0d27ba69"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.1/shoal-v0.28.1-linux-x86_64"
      sha256 "93b9586d04bef18c99d9fff1e3a48f004640c3ce3258e34fe54e112edc51bd83"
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
