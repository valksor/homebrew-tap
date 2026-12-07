class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.3/margrave-v0.6.3-macos-arm64.tar.gz"
      sha256 "65649c2d29f96fb07b25115db658fda5a9d755c668bac551438f6e663be24650"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.6.3/margrave-v0.6.3-linux-x64.tar.gz"
      sha256 "ff709a6375279dcdd2f8d4691e7e009f2e59ab4b70f3fa87344caed393861f7b"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.3/margrave-v0.6.3-linux-arm64.tar.gz"
      sha256 "4f4ae9aec32327059a98fac65e2ad73d570b1e0d57a1bc9eecb67976f51a998a"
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
