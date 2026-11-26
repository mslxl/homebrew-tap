cask "natcatty" do
  arch arm: "arm64", intel: "amd64"

  version "0.2.1"
  sha256 arm:   "88066cf6f13798c969c670a1115e4b24daed0599d3943b5f67577f3b05c8d046",
         intel: "033a328748cb94d77e23d70b96abebe916bbc035cae7a332a0cfaf49842fbc14"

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
