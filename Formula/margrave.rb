class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.5.0/margrave-v0.5.0-macos-arm64.tar.gz"
      sha256 "51cc0a70155975ffea963e1f6a62d125b46437c23fd5c15ec63e908691eee0fd"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.5.0/margrave-v0.5.0-linux-x64.tar.gz"
      sha256 "6a7e2ed8ec77e40c0a2e015ca62f1a0124be903475a3645b6f1240ec4c40e1d3"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.5.0/margrave-v0.5.0-linux-arm64.tar.gz"
      sha256 "ab1c7b77b0c34dec224d12985d120ac32b3e74b48a1f7b6fbe12554e82f742d8"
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
