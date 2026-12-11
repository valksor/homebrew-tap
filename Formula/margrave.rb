class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.5/margrave-v0.6.5-macos-arm64.tar.gz"
      sha256 "e60c06c7ebf79a53512321d510a5566af5b885255709f4e5091bfa99d90299a0"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.6.5/margrave-v0.6.5-linux-x64.tar.gz"
      sha256 "e967d5b3737877994fdc77829f10bd99d2ade11d3b71262855cd688a92edc69e"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.5/margrave-v0.6.5-linux-arm64.tar.gz"
      sha256 "24b88405187888fe92da7e8c51f54b7fb27bc89d78210270952e3955fa5df4a3"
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
