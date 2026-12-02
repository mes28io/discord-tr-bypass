#!/bin/bash
# Removes the Discord bypass helpers. Discord and SpoofDPI themselves stay installed.
for l in local.discord-proxy-watch local.spoofdpi-discord; do
  launchctl bootout "gui/$(id -u)/$l" 2>/dev/null
  rm -f "$HOME/Library/LaunchAgents/$l.plist"
done
rm -rf "$HOME/Library/Application Support/discord-bypass"
echo "Discord bypass removed."
echo "To also remove SpoofDPI: brew uninstall spoofdpi"
