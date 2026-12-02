#!/bin/bash
# Optional ping fix for Macs on Wi-Fi.
# macOS's AWDL interface (used by AirDrop/Handoff) makes the Wi-Fi card hop channels,
# which causes ping spikes in games. This keeps AWDL off, except for 10 minutes
# after you click the "AirDrop Aç" app.
# Usage: sudo ./ping-fix/install.sh
set -e
[ "$(id -u)" = 0 ] || { echo "Run with sudo: sudo ./ping-fix/install.sh"; exit 1; }

mkdir -p /usr/local/sbin
cat > /usr/local/sbin/awdl-guard.sh <<'EOF'
#!/bin/bash
FLAG=/Users/Shared/.airdrop-allow
WINDOW=600
is_up() { /sbin/ifconfig awdl0 2>/dev/null | head -1 | grep -q "<UP"; }
while true; do
  if [ -f "$FLAG" ]; then
    age=$(( $(date +%s) - $(stat -f %m "$FLAG") ))
    if [ "$age" -lt "$WINDOW" ]; then
      is_up || /sbin/ifconfig awdl0 up
      sleep 3; continue
    fi
    rm -f "$FLAG"
  fi
  is_up && /sbin/ifconfig awdl0 down
  sleep 3
done
EOF
chown root:wheel /usr/local/sbin/awdl-guard.sh; chmod 755 /usr/local/sbin/awdl-guard.sh

cat > /Library/LaunchDaemons/local.awdl-guard.plist <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>local.awdl-guard</string>
  <key>ProgramArguments</key><array><string>/usr/local/sbin/awdl-guard.sh</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
</dict></plist>
EOF
chown root:wheel /Library/LaunchDaemons/local.awdl-guard.plist; chmod 644 /Library/LaunchDaemons/local.awdl-guard.plist
launchctl bootout system/local.awdl-guard 2>/dev/null || true
launchctl bootstrap system /Library/LaunchDaemons/local.awdl-guard.plist

# "AirDrop Aç" toggle app: opens AirDrop for 10 minutes, click again to close early
APP="/Applications/AirDrop Aç.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp /System/Library/CoreServices/Finder.app/Contents/Applications/AirDrop.app/Contents/Resources/*.icns \
   "$APP/Contents/Resources/AppIcon.icns" 2>/dev/null || true
cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>AirDrop Aç</string>
  <key>CFBundleIdentifier</key><string>local.airdrop-toggle</string>
  <key>CFBundleExecutable</key><string>toggle</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
</dict></plist>
EOF
cat > "$APP/Contents/MacOS/toggle" <<'EOF'
#!/bin/bash
FLAG=/Users/Shared/.airdrop-allow
if [ -f "$FLAG" ]; then
  rm -f "$FLAG"
  osascript -e 'display notification "AirDrop kapatıldı, ping koruması açık." with title "AirDrop"'
else
  touch "$FLAG"
  osascript -e 'display notification "AirDrop 10 dakika açık. Bitince otomatik kapanır." with title "AirDrop"'
  sleep 4
  open /System/Library/CoreServices/Finder.app/Contents/Applications/AirDrop.app
fi
EOF
chmod 755 "$APP/Contents/MacOS/toggle"
SUDO_USER_NAME="${SUDO_USER:-$(stat -f %Su /dev/console)}"
chown -R "$SUDO_USER_NAME" "$APP" 2>/dev/null || true

echo "✅ Ping fix installed. AWDL stays off; use the 'AirDrop Aç' app when you need AirDrop."
echo "   To remove: sudo ./ping-fix/uninstall.sh"
