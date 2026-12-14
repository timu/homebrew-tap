class ThermoLog < Formula
  desc "Menu bar app for the Xiaomi LYWSD03MMC thermometer, fully local"
  homepage "https://github.com/timu/thermo-log"
  url "https://github.com/timu/thermo-log/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "831dd67a39a5ff2b1a8026d1d14b923505ed84a7fa89ae901543c1ffc4f10de1"
  license "MIT"

  depends_on macos: :sonoma

  def install
    # Compile for this Mac's architecture only; the app bundle stays in Homebrew's prefix.
    with_env(ARCHS: Hardware::CPU.arm? ? "arm64" : "x86_64") do
      system "./app/build.sh", "--no-install"
    end
    prefix.install "app/build/Thermo Log.app"
    (bin/"thermo-log").write <<~SH
      #!/bin/sh
      # Start Thermo Log (a menu bar app)
      exec open "#{opt_prefix}/Thermo Log.app" "$@"
    SH
  end

  def caveats
    <<~EOS
      Start Thermo Log with:
        thermo-log
      It lives in the menu bar. Use "Launch at Login" in its menu to start it automatically.
      macOS asks for Bluetooth access on first launch (and may ask again after upgrades).
      Your data stays in ~/Library/Application Support/ThermoLog.
    EOS
  end

  test do
    ENV["THERMOLOG_DIR"] = testpath
    assert_match "temp: 22.45, hum: 45",
      shell_output("'#{prefix}/Thermo Log.app/Contents/MacOS/ThermoLog' --decode c5082d860b")
  end
end
