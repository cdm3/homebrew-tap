cask "greycard" do
  version "0.14.1"
  sha256 "42cad656c247d981904fe144e1f9e04f0cc33f5e1989f2cc31e6e45ff7af9372"

  url "https://github.com/jessolmstead/greycard/releases/download/v#{version}/greycard-#{version}-aarch64-macos.tar.gz"
  name "greycard"
  desc "Color-accurate RAW photo editor"
  homepage "https://github.com/jessolmstead/greycard"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :ventura # upstream requires 13.4+

  app "greycard-#{version}-aarch64-macos/greycard.app"
  # Symlinks (like upstream install.sh) so each binary still finds
  # libwebgpu_dawn.dylib beside itself inside the bundle.
  binary "#{appdir}/greycard.app/Contents/MacOS/greycard"
  binary "#{appdir}/greycard.app/Contents/MacOS/greycard-ui"

  # Not notarized: clear quarantine the same way upstream install.sh does,
  # otherwise Gatekeeper refuses the first launch.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/greycard.app"]
  end

  zap trash: [
    "~/Library/Application Support/greycard",
    "~/Library/Caches/greycard",
    "~/Library/Logs/greycard",
  ]
end
