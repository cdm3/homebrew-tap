cask "greycard" do
  version "0.14.0"
  sha256 "7da389e9f9126d4c867b4cf1dcd85f4f9054b591632fd34bacbc56a91389bbcc"

  url "https://github.com/jessolmstead/greycard/releases/download/v#{version}/greycard-#{version}-aarch64-macos.tar.gz"
  name "greycard"
  desc "Color-accurate RAW photo editor"
  homepage "https://github.com/jessolmstead/greycard"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: ">= :ventura" # upstream requires 13.4+

  app "greycard-#{version}-aarch64-macos/greycard.app"
  # Symlinks (like upstream install.sh) so each binary still finds
  # libwebgpu_dawn.dylib beside itself inside the bundle.
  binary "#{appdir}/greycard.app/Contents/MacOS/greycard"
  binary "#{appdir}/greycard.app/Contents/MacOS/greycard-ui"

  # Not notarized: clear quarantine the same way upstream install.sh does,
  # otherwise Gatekeeper refuses the first launch.
  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/greycard.app"],
                   sudo: false
  end

  zap trash: [
    "~/Library/Application Support/greycard",
    "~/Library/Caches/greycard",
    "~/Library/Logs/greycard",
  ]
end
