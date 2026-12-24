cask "sleepky" do
  version "0.1.2"
  sha256 "3a515cd2f3a3f0f003b9ff3f95909d0b465938870c0f1e6d923da0d888f4b220"

  url "https://github.com/valksor/sleepky/releases/download/v#{version}/Sleepky-#{version}.zip"
  name "Sleepky"
  desc "Menu bar switch that turns the keyboard off for cleaning"
  homepage "https://github.com/valksor/sleepky"

  depends_on macos: :sequoia

  app "Sleepky.app"

  uninstall quit: "com.valksor.sleepky"
end
