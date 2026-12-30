cask "beech" do
  version "0.2.0"
  sha256 "c990a76504e483243aa5e860a171909cb823b8c481abcc0b74db8a8a51df2cf8"

  url "https://github.com/valksor/beech/releases/download/v#{version}/beech-v#{version}-darwin-arm64.tar.gz"
  name "Beech"
  desc "Manage tools and context for coding agents"
  homepage "https://github.com/valksor/beech"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  binary "beech"
end
