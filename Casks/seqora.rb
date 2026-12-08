cask "seqora" do
  version "0.6.5"
  sha256 arm:          "5a74c1e62cdd4656de2c539c6355b942441e53fa9d3bda0445220cd80729f008",
         intel:        "5a74c1e62cdd4656de2c539c6355b942441e53fa9d3bda0445220cd80729f008",
         x86_64_linux: "6649b194cc9f30bdb9f19316542813982168f6123557ea8b2345bee42205c572"

  on_macos do
    url "https://releases.seqora.dev/releases/#{version}/downloads/Seqora_#{version}_universal.dmg"

    depends_on macos: :monterey

    app "Seqora.app"

    zap trash: [
      "~/.seqora",
      "~/Library/Application Support/com.seqora.app",
      "~/Library/Caches/com.seqora.app",
      "~/Library/Caches/seqora",
      "~/Library/WebKit/com.seqora.app",
      "~/Library/WebKit/seqora",
    ]
  end
  on_linux do
    url "https://releases.seqora.dev/releases/#{version}/downloads/Seqora_#{version}_amd64.AppImage"

    depends_on arch: :x86_64

    app_image "Seqora_#{version}_amd64.AppImage", target: "Seqora.AppImage"

    zap trash: [
      "~/.cache/com.seqora.app",
      "~/.cache/seqora",
      "~/.config/com.seqora.app",
      "~/.local/share/com.seqora.app",
      "~/.local/share/seqora",
      "~/.seqora",
    ]
  end

  name "Seqora"
  desc "Database client for PostgreSQL, MySQL, MariaDB and SQLite"
  homepage "https://seqora.dev/"

  livecheck do
    url "https://releases.seqora.dev/channels/tester/latest.json"
    strategy :json do |json|
      latest = json["version"]
      latest unless latest&.include?("-")
    end
  end

  auto_updates true
end
