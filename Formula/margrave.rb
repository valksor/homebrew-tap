class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.2/margrave-v0.6.2-macos-arm64.tar.gz"
      sha256 "180437d1597c76992112381edf6258867ad3319c36fb74b9de38e381b3cf8ad5"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.6.2/margrave-v0.6.2-linux-x64.tar.gz"
      sha256 "1a9906ccbbd98cacee259a44ae1b198d02ac6399a1e772bb5c9337622420b287"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.2/margrave-v0.6.2-linux-arm64.tar.gz"
      sha256 "e0472832926ca49c9150269ed483fda0487590538c87385a2a0b0cb300c47331"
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
