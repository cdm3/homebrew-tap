cask "creality-scan" do
  version "4.3.4"
  sha256 "f1b65ad4d9072d05893ff6fb25093ddf7bdbea28388bfee22d763085c1f1a350"

  # The CDN path contains a per-release hash; bin/bump-creality-scan.sh rewrites it.
  url "https://file2-cdn.creality.com/file/8075324a7db741aacc1f85afcf0fb831/CrealityScan_mac_#{version}.pkg"
  name "Creality Scan"
  desc "Software for Creality 3D scanners"
  homepage "https://www.creality.com/download"

  livecheck do
    url "https://www.creality.com/download"
    regex(/CrealityScan_mac_(\d+(?:\.\d+)+)\.pkg/i)
  end

  pkg "CrealityScan_mac_#{version}.pkg"

  # The installer also adds a root helper (RPCServer) run via a LaunchAgent and a
  # passwordless-sudo rule for it in /etc/sudoers.d; uninstall removes all of it.
  uninstall quit:      "com.creality.crealityscan",
            launchctl: "com.creality.RPCServer",
            pkgutil:   "com.creality.crealityscan",
            delete:    [
              "/Applications/CrealityScan Diagnostics.app",
              "/Applications/CrealityScan.app",
              "/Library/Creality",
              "/Library/LaunchAgents/com.creality.RPCServer.plist",
              "/private/etc/sudoers.d/creality_rpcserver",
            ]

  zap trash: [
    "~/Library/Caches/com.creality.crealityscan",
    "~/Library/Preferences/com.creality.crealityscan.plist",
    "~/Library/Saved Application State/com.creality.crealityscan.savedState",
  ]
end
