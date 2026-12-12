class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.7.0/margrave-v0.7.0-macos-arm64.tar.gz"
      sha256 "a2e5fa0cd1fb3cc91e606a6d5274c01f01a5c9856d715cc15ab2b91853643218"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.7.0/margrave-v0.7.0-linux-x64.tar.gz"
      sha256 "4e32c17ba63278039299e990304eae2cb68825b73690125147d6e1118ad0189c"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.7.0/margrave-v0.7.0-linux-arm64.tar.gz"
      sha256 "4faf4b95dd6f78a93b56a180ac7e639abc7423ea225a7358638a540fd883bfd8"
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
