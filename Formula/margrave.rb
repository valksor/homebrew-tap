class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.9.0/margrave-v0.9.0-macos-arm64.tar.gz"
      sha256 "9888298a542e1cee5b2b676e1523face7d64f1f7a2ee2306bd030a1d17d80ed9"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.9.0/margrave-v0.9.0-linux-x64.tar.gz"
      sha256 "afa70180ad540835e02b1a99431d0c4e1ad6c7fc3211a1eae80c0686922470d5"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.9.0/margrave-v0.9.0-linux-arm64.tar.gz"
      sha256 "43f5f4dde21d1b4dac45e4d4c5067dadeb0929ba7c51e7fc0218253016662a78"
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
