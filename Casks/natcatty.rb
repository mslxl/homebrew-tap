cask "natcatty" do
  arch arm: "arm64", intel: "amd64"

  version "0.2.18"
  sha256 arm:   "33c35559dac901664884e57b0128095e0e88fbe7d648b99131cc8b6ff14eaa7d",
         intel: "d32ef060467f0de2bd38affd7761394acddd0bfae5581eadfd8a455d53b1b6ac"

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
