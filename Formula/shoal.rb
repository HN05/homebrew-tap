class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: f604602d9572286ee1304ad378fb5c9963ba95e2
  version "0.28.13"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.13/shoal-v0.28.13-macos-arm64-app.tar.gz"
      sha256 "473fe4528d0081cf36e6b366211ef807b453d3ca95f903274cfb07d2cc632135"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.13/shoal-v0.28.13-macos-x86_64-app.tar.gz"
      sha256 "928794d8b702d0284f04052a3977cb098bcdf5380f7445b9f3aa372749af6f90"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.13/shoal-v0.28.13-linux-arm64"
      sha256 "1b1a884170bb27595bbd40a3304625a5af362983d5aa443d2f067b7a4283c455"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.13/shoal-v0.28.13-linux-x86_64"
      sha256 "35246b7c47d47f98fc5ef5db6726177393d024b585c3bfeb9dee94a92abac441"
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
