cask "natcatty" do
  arch arm: "arm64", intel: "amd64"

  version "0.2.22"
  sha256 arm:   "d4b10feeb07e79921219e6e3d6e39190469cb50901a3e00c3846bdf8c5fd4e8f",
         intel: "4a8f8e7fe26ee392d11b2386ec8406d822c8ec999602e8d8dfa11ac8f5b41543"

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
