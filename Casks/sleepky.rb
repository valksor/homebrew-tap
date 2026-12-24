cask "sleepky" do
  version "0.1.1"
  sha256 "279701de5ff1e9337a6968b618ed4c353a0ffa1e2f0656453595504e6e35edd2"

  url "https://github.com/valksor/sleepky/releases/download/v#{version}/Sleepky-#{version}.zip"
  name "Sleepky"
  desc "Menu bar switch that turns the keyboard off for cleaning"
  homepage "https://github.com/valksor/sleepky"

  depends_on macos: :sequoia

  app "Sleepky.app"

  uninstall quit: "com.valksor.sleepky"
end
