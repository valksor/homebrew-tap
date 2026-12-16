class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.8.1/margrave-v0.8.1-macos-arm64.tar.gz"
      sha256 "8e15aca2f40a4fabc7acf5885dd09d95395557b25b1aaf920b9c1c4a10d7f0a9"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.8.1/margrave-v0.8.1-linux-x64.tar.gz"
      sha256 "041c7fe8cd36e263701589884fffac4130a920d434a489c982aafc83a2ec8ffc"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.8.1/margrave-v0.8.1-linux-arm64.tar.gz"
      sha256 "43a87c2f9b8bdb196007273463d0f4b7ba906f5a0d06571a2de334d156058c5a"
    end
  end

  def install
    libexec.install Dir["*"]

    # A wrapper, not a symlink: the binary sees the stable opt path as the path
    # it was started from, so `margrave wrap` output survives `brew upgrade`.
    (bin/"margrave").write <<~SH
      #!/bin/sh
      exec "#{opt_libexec}/bin/margrave" "$@"
    SH
    chmod 0755, bin/"margrave"
  end

  test do
    system bin/"margrave", "--help"
    system libexec/"vendor/ripwire/ripwire", "--version"
    assert_path_exists libexec/"licenses/node/LICENSE"
  end
end
