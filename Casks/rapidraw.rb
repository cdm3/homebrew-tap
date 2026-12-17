cask "rapidraw" do
  arch arm: "macos-15_aarch64", intel: "macos-15-intel_x64"

  version "1.7.4"
  sha256 arm:   "d1b1d073287ae51d0678714bfc4313d25a31b10285d1557809dfc8990e090b2a",
         intel: "837fe081b2c21cec3604d76d44140fa93ab6ef737732c9b2e6a093ea89bce652"

  url "https://github.com/CyberTimon/RapidRAW/releases/download/v#{version}/02_RapidRAW_v#{version}_#{arch}.dmg"
  name "RapidRAW"
  desc "GPU-accelerated RAW photo editor"
  homepage "https://github.com/CyberTimon/RapidRAW"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "RapidRAW.app"

  # Ad-hoc signed, not notarized: clear quarantine, otherwise Gatekeeper
  # refuses the first launch.
  # Deliberately the legacy `postflight` (deprecated warning is expected): the newer
  # `postflight_steps` runs in Homebrew's sandbox, where macOS denies xattr writes
  # to apps in /Applications ("Operation not permitted").
  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/RapidRAW.app"],
                   sudo: false
  end

  zap trash: [
    "~/Library/Application Support/io.github.CyberTimon.RapidRAW",
    "~/Library/Caches/io.github.CyberTimon.RapidRAW",
    "~/Library/Preferences/io.github.CyberTimon.RapidRAW.plist",
    "~/Library/Saved Application State/io.github.CyberTimon.RapidRAW.savedState",
    "~/Library/WebKit/io.github.CyberTimon.RapidRAW",
  ]
end
