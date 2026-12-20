class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.8.2/margrave-v0.8.2-macos-arm64.tar.gz"
      sha256 "c40dec15543f6af1427e33c851e95597f7715a88939c471e1a360cfe27add13b"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.8.2/margrave-v0.8.2-linux-x64.tar.gz"
      sha256 "12a8677383ce950bd4492cab6118c8a9199b04541c461849035e21a8307bff2c"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.8.2/margrave-v0.8.2-linux-arm64.tar.gz"
      sha256 "1ac70adfee2a84ccd8680f3a70a32043b1f0840b5a2ecce672308a9ed5317329"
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
