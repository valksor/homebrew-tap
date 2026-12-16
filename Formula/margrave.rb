class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.8.0/margrave-v0.8.0-macos-arm64.tar.gz"
      sha256 "3d6213e657306548cefbdd188e30e0fc0fa3bacea5bbdd49b588f63643bffe28"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.8.0/margrave-v0.8.0-linux-x64.tar.gz"
      sha256 "d677b22384f9f2bd9bba5b4ae72837c0c67683348336e565abc34015cb523164"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.8.0/margrave-v0.8.0-linux-arm64.tar.gz"
      sha256 "84ce72ec7be03a9bc00c0ff2df6a94da110cebf4052467d01e5afe20ee8aac17"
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
