cask "natcatty" do
  arch arm: "arm64", intel: "amd64"

  version "0.1.0"
  sha256 arm:   "fbe98452f5422a3794909ab7abb3a9d01e856a04a71cc597921c3741abab91ab",
         intel: "42033dc65d489dcb945e9abc1b99c396fd698596e2011b0129e67f75b36ef178"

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
