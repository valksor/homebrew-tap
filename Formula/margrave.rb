class Margrave < Formula
  desc "On-demand skill router: one skill store, ranked search, load on demand"
  homepage "https://github.com/valksor/margrave"
  license "BSD-3-Clause"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.0/margrave-v0.6.0-macos-arm64.tar.gz"
      sha256 "8951cea4acbb24e3e0459eb4a3c1da62618e65c94c5fe0e79e351dc617284a57"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/valksor/margrave/releases/download/v0.6.0/margrave-v0.6.0-linux-x64.tar.gz"
      sha256 "c85d301e45f311c3b172f2a47a342c1f13496d1eab99701784e9f29526a62bb8"
    end

    on_arm do
      url "https://github.com/valksor/margrave/releases/download/v0.6.0/margrave-v0.6.0-linux-arm64.tar.gz"
      sha256 "8d5e9e8d7fc493b5dd8265c9c6360f3fb9c8fd61e47715927f0762dd3c652889"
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
