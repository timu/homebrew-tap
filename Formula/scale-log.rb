class ScaleLog < Formula
  desc "Menu bar app for the Xiaomi Mi Body Composition Scale 2, fully local"
  homepage "https://github.com/timu/scale-log"
  url "https://github.com/timu/scale-log/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "89bd88fdd2195c429c88f45fb90403939cffdbc3756f3c098cfb8d6ce2b0de09"
  license "MIT"

  depends_on macos: :sonoma

  def install
    # Compile for this Mac's architecture only; the app bundle stays in Homebrew's prefix.
    with_env(ARCHS: Hardware::CPU.arm? ? "arm64" : "x86_64") do
      system "./app/build.sh", "--no-install"
    end
    prefix.install "app/build/Scale Log.app"
    (bin/"scale-log").write <<~SH
      #!/bin/sh
      # Start Scale Log (a menu bar app)
      exec open "#{opt_prefix}/Scale Log.app" "$@"
    SH
  end

  def caveats
    <<~EOS
      Start Scale Log with:
        scale-log
      It lives in the menu bar. Use "Launch at Login" in its menu to start it automatically.
      macOS asks for Bluetooth access on first launch (and may ask again after upgrades).
      Your data stays in ~/Library/Application Support/ScaleLog.
    EOS
  end

  test do
    ENV["SCALELOG_DIR"] = testpath
    assert_match "no BODY csv",
      shell_output("'#{prefix}/Scale Log.app/Contents/MacOS/ScaleLog' --import-zepp #{testpath}")
  end
end
