cask "rapidraw" do
  arch arm: "macos-15_aarch64", intel: "macos-15-intel_x64"

  version "1.7.3"
  sha256 arm:   "f813ebfdc9f2d7d28b86d0742303a5db0b9b23245711516dd1a684be44fca5a1",
         intel: "2cbd54f3139239e303ace3069fffca0a010fb4c041c9b6d574fc77d19e2df4d3"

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
