#!/bin/bash
[ "$(id -u)" = 0 ] || { echo "Run with sudo: sudo ./ping-fix/uninstall.sh"; exit 1; }
launchctl bootout system/local.awdl-guard 2>/dev/null
rm -f /Library/LaunchDaemons/local.awdl-guard.plist /usr/local/sbin/awdl-guard.sh /Users/Shared/.airdrop-allow
rm -rf "/Applications/AirDrop Aç.app"
/sbin/ifconfig awdl0 up
echo "Ping fix removed, AirDrop back to normal."
