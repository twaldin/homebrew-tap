# Written by twaldin/easl's Desktop release workflow (clients/desktop/packaging/homebrew-cask.sh).
cask "easl-desktop" do
  version "0.3.19"
  sha256 "2473a5f8f8e8b9c838c2d37fb60db16f0c7893d012702449a3f29293750317c2"

  url "https://github.com/twaldin/easl/releases/download/desktop-v#{version}/easl-desktop-macos-arm64.zip"
  name "Easl Desktop"
  desc "Board for coding agents: terminals, code, notes and browser tiles"
  homepage "https://easl.sh/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "easl-desktop.app"

  # The archive is notarized and pinned by its sha256, so the flag would only ask for a confirmation.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/easl-desktop.app"], must_succeed: false
  end

  uninstall quit: "sh.easl.desktop"

  # Boards stay: they are in ~/Library/Application Support/Easl, which easl.app shares.
  zap trash: [
    "~/Library/Application Support/EaslDesktop",
    "~/Library/Preferences/sh.easl.desktop.plist",
    "~/Library/Saved Application State/sh.easl.desktop.savedState",
  ]
end
