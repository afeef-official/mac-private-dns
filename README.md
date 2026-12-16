# Private DNS for macOS

Android has a "Private DNS" setting. macOS doesn't. This gives your Mac a one-click version, using
AdGuard DNS over TLS (`dns.adguard-dns.com`) to block ads and trackers.

## How it works

- [AdGuard's dnsproxy](https://github.com/AdguardTeam/dnsproxy) runs as a background service on `127.0.0.1` and `::1`.
- It forwards your DNS queries to AdGuard over TLS.
- A toggle script points Wi-Fi DNS at it (on) or restores your previous DNS (off).
- A Shortcut runs the toggle from Control Center.

## Requirements

- Apple silicon Mac
- Admin password
- Wi-Fi (for another network service, edit `SVC` in the toggle and in `uninstall.sh`)

## Install

```bash
git clone https://github.com/afeef-official/mac-private-dns.git
cd mac-private-dns
bash setup.sh
```

The script downloads dnsproxy v0.87.1, checks its SHA-256, installs the service and leaves Private DNS on.

## Add the toggle to Control Center

1. In **Shortcuts → Settings → Advanced**, turn on **Allow Running Scripts**.
2. Create a shortcut named **Private DNS** with a **Run Shell Script** action:
   ```bash
   "$HOME/.local/bin/adguard-dns-toggle"
   ```
3. Open **Control Center → Edit Controls**, add the **Shortcut** control and choose **Private DNS**.

## Uninstall

```bash
bash uninstall.sh
```

## Notes

- A VPN, or a browser's "secure DNS" setting, can bypass this.
- Turn it off if a public Wi-Fi login page won't load.
- This is an unofficial project, not affiliated with AdGuard.
