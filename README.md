# Private DNS for macOS

Block many ads and trackers on your Mac, and switch it on or off with one click.

Android phones have a **Private DNS** setting where you can type `dns.adguard-dns.com`. macOS has no such setting, so this project adds one.

## What does it do?

Every time you open a website, your Mac asks a **DNS server** for that site's address, a bit like looking up a contact in a phone book. Normally these questions are not encrypted.

With Private DNS **on**:

- Your DNS questions are **encrypted** (DNS over TLS), so others on your network can't easily read them.
- They go to **AdGuard DNS**, which refuses to give out the address of many ad and tracker domains.

It is **not a VPN**. It does not hide your IP address or encrypt the rest of your traffic.

## What you need

- A Mac with **Apple silicon** (M1 or newer). Check in **Apple menu → About This Mac**.
- Your Mac's **admin password**.
- A **Wi-Fi** connection (see [Using Ethernet](#using-ethernet) otherwise).

## Step 1: Download

1. At the top of this page, click the green **Code** button.
2. Click **Download ZIP**.
3. Open your **Downloads** folder. If you see a `.zip` file, double-click it. You should now have a folder called `mac-private-dns-main`.

## Step 2: Install

1. Open **Terminal** (press `Command + Space`, type `Terminal`, press `Return`).
2. Paste this and press `Return`:

   ```bash
   cd ~/Downloads/mac-private-dns-main
   bash setup.sh
   ```

3. When it asks for a password, type your Mac password and press `Return`. **Nothing appears while you type.** That is normal.
4. Wait for `Done. Private DNS is ON.`

## Step 3: Add the one-click switch

1. Open the **Shortcuts** app.
2. In the menu bar, choose **Shortcuts → Settings → Advanced** and turn on **Allow Running Scripts**.
3. Click **+** to make a new shortcut and name it **Private DNS**.
4. Search for **Run Shell Script** and add it.
5. Replace the text in its box with:

   ```bash
   "$HOME/.local/bin/adguard-dns-toggle"
   ```

6. Click the **▶** button to test it. You should see an **OFF** notification. Click again for **ON**.

### Put it in Control Center

On macOS Tahoe or newer:

1. Click the **Control Center** icon at the top right of your screen.
2. Click **Edit Controls**.
3. Search for **Shortcut**, add it, and choose **Private DNS**.

On older versions of macOS, open the shortcut's details (**ⓘ**) and tick **Pin in Menu Bar**.

## Check that it works

With Private DNS on, paste this into Terminal:

```bash
dig +short @127.0.0.1 doubleclick.net
```

`doubleclick.net` is an advertising domain. If the answer is `0.0.0.0`, it is being blocked.

## Use it from Terminal

| Command | What it does |
| --- | --- |
| `~/.local/bin/adguard-dns-toggle` | Switch between on and off |
| `~/.local/bin/adguard-dns-toggle on` | Turn on |
| `~/.local/bin/adguard-dns-toggle off` | Turn off |

## Troubleshooting

**Websites stopped loading.** Turn Private DNS off. If that doesn't help, run this to go back to automatic DNS:

```bash
networksetup -setdnsservers Wi-Fi Empty
```

**A public Wi-Fi login page won't open.** Turn Private DNS off, sign in, then turn it on again.

**"Service not answering".** Restart the background service:

```bash
sudo launchctl kickstart -k system/local.adguard-dnsproxy
```

**Ads still appear.** DNS blocking can't remove ads served from the same address as the content, such as many YouTube ads. Also check your browser's **secure DNS** setting and any VPN, as both can bypass this.

### Using Ethernet

The scripts change **Wi-Fi** only. For another connection, find its name with `networksetup -listallnetworkservices`. Before installing, replace `Wi-Fi` in the `SVC="Wi-Fi"` line of `setup.sh` and in `uninstall.sh`.

## Uninstall

```bash
cd ~/Downloads/mac-private-dns-main
bash uninstall.sh
```

Then delete the **Private DNS** shortcut in the Shortcuts app.

## What gets installed

| File | Purpose |
| --- | --- |
| `/usr/local/libexec/adguard-dnsproxy` | [AdGuard's dnsproxy](https://github.com/AdguardTeam/dnsproxy) v0.87.1, checked by SHA-256 |
| `/Library/LaunchDaemons/local.adguard-dnsproxy.plist` | Starts it automatically |
| `~/.local/bin/adguard-dns-toggle` | The on/off switch |
| `~/.config/adguard-dns/` | Remembers your previous DNS |

## Privacy

While Private DNS is on, AdGuard receives your DNS questions. Read [AdGuard DNS's privacy policy](https://adguard-dns.io/privacy.html) before using it.

## Licence

[MIT](LICENSE). This is an unofficial project, not affiliated with AdGuard.
