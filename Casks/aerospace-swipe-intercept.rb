cask "aerospace-swipe-intercept" do
  version "1.0.0"
  sha256 "298ed0c31e289f66162b8d8ea920b8a4a282772168326cf2aeec80e2718f5f65"

  url "https://github.com/samcolmanetti/aerospace-swipe-intercept/releases/download/v#{version}/AerospaceSwipeIntercept-v#{version}.zip"
  name "AerospaceSwipeIntercept"
  desc "Intercepts trackpad dock-swipe gestures and redirects them to AeroSpace workspace switching"
  homepage "https://github.com/samcolmanetti/aerospace-swipe-intercept"

  app "AerospaceSwipeIntercept.app"

  postflight do
    plist_path = "#{Dir.home}/Library/LaunchAgents/com.samcolmanetti.aerospace-swipe-intercept.plist"
    plist_content = <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
        "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
        <key>Label</key>
        <string>com.samcolmanetti.aerospace-swipe-intercept</string>
        <key>ProgramArguments</key>
        <array>
          <string>/Applications/AerospaceSwipeIntercept.app/Contents/MacOS/aerospace-swipe-intercept</string>
        </array>
        <key>RunAtLoad</key>
        <true/>
        <key>KeepAlive</key>
        <true/>
        <key>StandardErrorPath</key>
        <string>#{Dir.home}/Library/Logs/aerospace-swipe-intercept.log</string>
        <key>StandardOutPath</key>
        <string>#{Dir.home}/Library/Logs/aerospace-swipe-intercept.log</string>
      </dict>
      </plist>
    XML
    File.write(plist_path, plist_content)
    system_command "/bin/launchctl",
                   args: ["bootstrap", "gui/#{Process.uid}", plist_path],
                   sudo: false
  end

  uninstall launchctl: "com.samcolmanetti.aerospace-swipe-intercept",
            delete:    "#{Dir.home}/Library/LaunchAgents/com.samcolmanetti.aerospace-swipe-intercept.plist"

  zap trash: [
    "~/Library/Logs/aerospace-swipe-intercept.log",
  ]

  caveats <<~EOS
    AerospaceSwipeIntercept requires Accessibility permission to intercept trackpad gestures.

    After installation, grant access in:
      System Settings > Privacy & Security > Accessibility

    IMPORTANT: After running `brew upgrade aerospace-swipe-intercept`, you must
    toggle the Accessibility permission off and back on in System Settings.
    The new binary has a different code signature and macOS will block it until
    you re-authorize.

    Logs are written to ~/Library/Logs/aerospace-swipe-intercept.log (no sudo).
    For verbose per-event tracing, toggle debug mode at runtime:
      killall -USR1 aerospace-swipe-intercept
  EOS
end
