class Shoal < Formula
  desc "Local workspaces and resource allocation for coding agents"
  homepage "https://github.com/HN05/shoal"
  # Release commit: 3d2ff4768a26e6a834589ec4807d23813e811371
  version "0.28.5"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.5/shoal-v0.28.5-macos-arm64-app.tar.gz"
      sha256 "e0a12b919e1a9968c8bc9326640653715a1f846d1326ad92b86a3ce9080740f4"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.5/shoal-v0.28.5-macos-x86_64-app.tar.gz"
      sha256 "0158ce2d2da1603fb12c5cc149cc50daeca784871f192df13813791046950c31"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/HN05/shoal/releases/download/v0.28.5/shoal-v0.28.5-linux-arm64"
      sha256 "cf337232b80fbdfe09bf95ee390e6eacb3139d5dd1b20937fb076b9f222cefcd"
    end
    on_intel do
      url "https://github.com/HN05/shoal/releases/download/v0.28.5/shoal-v0.28.5-linux-x86_64"
      sha256 "9a482dba34f943730b0643a82ea41683bf277915d6d4da9fbce737b365549294"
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
