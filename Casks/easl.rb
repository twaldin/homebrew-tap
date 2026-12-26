# Written by twaldin/easl's Release workflow (scripts/homebrew-cask.sh); the next release replaces it.
cask "easl" do
  version "0.3.15"
  sha256 "290b2020399a7cc23769b64e8fbef1940ff2f8ca7c5e25d1ff65c65a88733ad1"

  url "https://github.com/twaldin/easl/releases/download/v#{version}/easl-#{version}.zip"
  name "easl"
  desc "Board for coding agents: terminals, code, notes and browser tiles"
  homepage "https://easl.sh/"

  livecheck do
    url "https://easl.sh/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "easl.app"

  # Gatekeeper's first-launch prompt can open on a Space nobody is looking at, and a launch from an
  # agent's shell (open -g, the easl CLI inside the app) then waits on it with nothing shown (easl#60).
  # The Release workflow writes this cask only for a zip spctl accepted as notarized, and sha256 pins
  # that zip, so the flag only asks for a confirmation. If clearing it fails, the app keeps it.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/easl.app"], must_succeed: false
  end

  # Quitting keeps terminal tiles running (zmx holds their sessions); boards are saved on quit.
  uninstall quit: "net.waldin.easl"

  # docs/install.md "Uninstall": boards, the browser profile, preferences, caches and the logs zmx
  # keeps for easl's terminal sessions.
  zap trash: [
    "~/.local/state/zmx/logs/canvas-obj_*.log",
    "~/.omp/agent/extensions/easl.ts",
    "~/Library/Application Support/Easl",
    "~/Library/Application Support/Easl-stale-*",
    "~/Library/Caches/net.waldin.easl",
    "~/Library/HTTPStorages/net.waldin.easl*",
    "~/Library/Preferences/net.waldin.easl.plist",
    "~/Library/WebKit/net.waldin.easl",
  ]

  caveats <<~CAVEATS
    Easl Desktop, for macOS, Windows and Linux, is easl's new app:
      brew install --cask twaldin/tap/easl-desktop

    Terminal tiles need zmx; the easl CLI, agent integrations, and host-file helpers need Bun 1.4.3 or later:
      brew install neurosnap/tap/zmx oven-sh/bun/bun

    For omp, link easl's extension:
      mkdir -p ~/.omp/agent/extensions
      ln -sf #{appdir.join("easl.app/Contents/Resources/extensions/omp/easl.ts").to_s.shellescape} ~/.omp/agent/extensions/easl.ts
  CAVEATS
end
