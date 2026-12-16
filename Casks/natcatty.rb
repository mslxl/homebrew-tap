cask "natcatty" do
  arch arm: "arm64", intel: "amd64"

  version "0.2.41"
  sha256 arm:   "e73096fe465f3e839f5924879db3ada4eac42d54095bac929c5d5c404e64cc1a",
         intel: "c3c814f954a05c2e01f8fe6fdf330c54e11e0ee3eb783bbf251584716a4e40bf"

  url "https://github.com/mslxl/Natcatty/releases/download/v#{version}/natcatty-#{version}-macos-#{arch}.dmg"
  name "Natcatty"
  desc "Native terminal and connection manager"
  homepage "https://github.com/mslxl/Natcatty"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "Natcatty.app"

  uninstall quit: "io.github.mslxl.natcatty"

  zap trash: [
    "~/Library/Application Support/Natcatty",
    "~/Library/Caches/Natcatty",
    "~/Library/Logs/Natcatty",
    "~/Library/Preferences/io.github.mslxl.natcatty.plist",
    "~/Library/Saved Application State/io.github.mslxl.natcatty.savedState",
  ]

  caveats <<~EOS
    Natcatty is ad hoc signed and not notarized. macOS Gatekeeper blocks the
    first launch, and each upgrade, until you approve it in System Settings →
    Privacy & Security → Open Anyway. To skip that prompt instead, run:
      xattr -dr com.apple.quarantine "#{appdir}/Natcatty.app"
  EOS
end
