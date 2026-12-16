#!/bin/bash
# Removes the service and toggle. Run as your normal user:  bash uninstall.sh
set -euo pipefail
[ "$(id -u)" -ne 0 ] || { echo "Run without sudo."; exit 1; }
LABEL=local.adguard-dnsproxy
TOGGLE="$HOME/.local/bin/adguard-dns-toggle"
# restore your previous DNS first, so you are never left pointing at a stopped service
if networksetup -getdnsservers "Wi-Fi" | grep -qx "127.0.0.1"; then
  "$TOGGLE" off || { echo "Could not restore DNS. Nothing was removed."; exit 1; }
fi
sudo launchctl bootout system/$LABEL 2>/dev/null || true
sudo rm -f /Library/LaunchDaemons/$LABEL.plist /usr/local/libexec/adguard-dnsproxy
rm -f "$TOGGLE"
rm -rf "$HOME/.config/adguard-dns"
echo "Removed. Delete the Private DNS shortcut in the Shortcuts app too."
