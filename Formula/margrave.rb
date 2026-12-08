class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.4/margrave-v0.6.4-macos-arm64.tar.gz"
      sha256 "98a9b15756e967566ddfa0487d543af2b4469fce2cab6d3f5bab1932418cc48f"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.6.4/margrave-v0.6.4-linux-x64.tar.gz"
      sha256 "31a83c077e0130ebac4ae17cc70b286503b3e359ed684f356a65352c88f984f6"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.4/margrave-v0.6.4-linux-arm64.tar.gz"
      sha256 "43fa7bc212c9e768fb87ab6d2a456fece68ce9e159268e328068efcb1acef3c0"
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
