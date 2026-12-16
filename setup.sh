#!/bin/bash
# AdGuard DNS over TLS for macOS: local dnsproxy service + on/off toggle.
# Run as your normal user:  bash setup.sh
set -euo pipefail

LABEL=local.adguard-dnsproxy
BIN=/usr/local/libexec/adguard-dnsproxy
PLIST=/Library/LaunchDaemons/$LABEL.plist
TOGGLE="$HOME/.local/bin/adguard-dns-toggle"

[ "$(id -u)" -ne 0 ] || { echo "Run without sudo."; exit 1; }

[ "$(uname -m)" = arm64 ] || { echo "This script is for Apple silicon Macs."; exit 1; }
VER=v0.87.1
URL="https://github.com/AdguardTeam/dnsproxy/releases/download/$VER/dnsproxy-darwin-arm64-$VER.tar.gz"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "1/4 Downloading dnsproxy $VER from AdGuard's GitHub..."
curl -fL --progress-bar -o "$TMP/dnsproxy.tar.gz" "$URL"
echo "f809f3facd1af317d4a7eaf01f4b40eb28b22695bec792273ec36cebbba520ce  $TMP/dnsproxy.tar.gz" | shasum -a 256 -c - >/dev/null || { echo "Checksum mismatch. Nothing was changed."; exit 1; }
tar -xzf "$TMP/dnsproxy.tar.gz" -C "$TMP"
NEW="$TMP/darwin-arm64/dnsproxy"
[ -f "$NEW" ] || { echo "Unexpected archive contents. Nothing was changed."; exit 1; }

echo "2/4 Setting up the background service (enter your Mac password)..."
sudo mkdir -p /usr/local/libexec
# root-owned copy, so the service never runs a user-writable file as root
sudo install -o root -g wheel -m 755 "$NEW" "$BIN"
sudo tee "$PLIST" >/dev/null <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array>
    <string>$BIN</string>
    <string>--listen=127.0.0.1</string>
    <string>--listen=::1</string>
    <string>--port=53</string>
    <string>--upstream=tls://dns.adguard-dns.com</string>
    <string>--bootstrap=94.140.14.14:53</string>
    <string>--cache</string>
  </array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
</dict></plist>
PL
sudo chown root:wheel "$PLIST"; sudo chmod 644 "$PLIST"
sudo launchctl bootout system/$LABEL 2>/dev/null || true
sleep 1
sudo launchctl bootstrap system "$PLIST"
sleep 3
[ -n "$(dig +short +time=5 @127.0.0.1 example.com)" ] || { echo "The service is not answering. Your DNS was NOT changed."; exit 1; }

echo "3/4 Creating the toggle..."
mkdir -p "$(dirname "$TOGGLE")" "$HOME/.config/adguard-dns"
cat > "$TOGGLE" <<'TG'
#!/bin/bash
# Usage: adguard-dns-toggle [on|off]   (no argument flips the current state)
SVC="Wi-Fi"
SAVE="$HOME/.config/adguard-dns/previous"
now="$(networksetup -getdnsservers "$SVC")"
want="${1:-}"
if [ -z "$want" ]; then
  if grep -qx "127.0.0.1" <<<"$now"; then want=off; else want=on; fi
fi
note() { echo "$1"; osascript -e "display notification \"$1\" with title \"Private DNS\"" 2>/dev/null || true; }
if [ "$want" = on ]; then
  [ -n "$(dig +short +time=5 @127.0.0.1 example.com)" ] || { note "Service not answering, left unchanged"; exit 1; }
  grep -qx "127.0.0.1" <<<"$now" || printf '%s\n' "$now" > "$SAVE"
  networksetup -setdnsservers "$SVC" 127.0.0.1 ::1 || { note "Could not turn on"; exit 1; }
  note "ON (AdGuard over TLS)"
else
  old="$(grep -E '^[0-9a-fA-F:.]+$' "$SAVE" 2>/dev/null || true)"
  networksetup -setdnsservers "$SVC" ${old:-Empty} || { note "Could not turn off"; exit 1; }
  note "OFF"
fi
dscacheutil -flushcache 2>/dev/null || true
TG
chmod 755 "$TOGGLE"

echo "4/4 Testing on and off..."
"$TOGGLE" on
sleep 2
echo "Ad domain lookup (0.0.0.0 means blocking works): $(dig +short +time=5 @127.0.0.1 doubleclick.net | head -1)"
"$TOGGLE" off
"$TOGGLE" on
echo "Done. Private DNS is ON."
