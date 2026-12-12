cask "freetube" do
  arch arm: "arm64", intel: "x64"

  version "0.26.1"
  sha256 arm:   "cc05eed309ea50005f69e8c082cabe75b94732f434477b77362e20393df0692b",
         intel: "2950663415b697bceef2e0feff2f92e8502b234cddd00ca2baea789de99e2670"

  url "https://github.com/FreeTubeApp/FreeTube/releases/download/v#{version}-beta/freetube-#{version}-beta-mac-#{arch}.dmg",
      verified: "github.com/FreeTubeApp/FreeTube/"
  name "FreeTube"
  desc "YouTube player focusing on privacy"
  homepage "https://freetubeapp.io/"

  # Kept current by .github/workflows/bump-freetube.yml
  livecheck do
    url "https://github.com/FreeTubeApp/FreeTube.git"
    regex(/^v?(\d+(?:\.\d+)+)-beta$/i)
  end

  depends_on macos: :ventura

  app "FreeTube.app"

  # FreeTube is only ad-hoc signed, so Gatekeeper blocks it while it is quarantined
  postflight_steps do
    run "/usr/bin/xattr",
        args:           ["-dr", "com.apple.quarantine", "FreeTube.app"],
        chdir:          "/Applications",
        writable_paths: ["/Applications/FreeTube.app"]
  end

  uninstall quit: "io.freetubeapp.freetube"

  zap trash: [
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/io.freetubeapp.freetube.sfl*",
    "~/Library/Application Support/FreeTube",
    "~/Library/Preferences/io.freetubeapp.freetube.plist",
    "~/Library/Saved Application State/io.freetubeapp.freetube.savedState",
  ]
end
