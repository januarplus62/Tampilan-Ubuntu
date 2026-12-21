# Ubuntu Server SSH Login Dashboard

Custom SSH login banner (MOTD) for Ubuntu Server. It displays a colored Ubuntu ASCII logo, a welcome message, operating-system details, network information, resource usage, active systemd services, and top running processes.

> This project changes the **SSH login display only**. It is not a security product, intrusion detection system, or server hardening tool.

## Preview

The dashboard displays sections for:

- **Welcome:** `SELAMAT DATANG KEMBALI DANI`
- **System information:** Ubuntu release, kernel, architecture, hostname, uptime
- **Network:** SSH client IP, local IPv4 addresses (one per line), public IP, default gateway, interface, approximate GeoIP location
- **Monitoring:** date, time, CPU, RAM, root filesystem usage
- **Background activity:** up to 10 running systemd services and 5 top processes by CPU usage

The dashboard branding is **UBUNTU**. The name **NEXUS** remains reserved for separate software/programming projects and is not used as the Ubuntu server dashboard name.

## Requirements

- Ubuntu Server with `/etc/update-motd.d/`
- `systemd`, `iproute2`, `procps`, `coreutils`, `awk`, `sed`
- `curl` and `python3` are optional but recommended for public-IP and GeoIP lookup

Install optional utilities if needed:

```bash
sudo apt update
sudo apt install -y curl python3 iproute2 procps
```

## Installation

Clone this repository:

```bash
git clone https://github.com/USERNAME/ubuntu-server-ssh-dashboard.git
cd ubuntu-server-ssh-dashboard
```

Run the installer:

```bash
sudo bash install.sh
```

The installer:

1. Backs up `/etc/update-motd.d/`, `/etc/pam.d/sshd`, and `/etc/ssh/sshd_config` when present.
2. Installs the dashboard as `/etc/update-motd.d/00-ubuntu-dashboard`.
3. Disables common default Ubuntu MOTD scripts to prevent duplicate welcome/update messages.
4. Does **not** edit SSH or PAM authentication configuration and does **not** restart SSH.

## Test

Run the MOTD scripts manually:

```bash
run-parts /etc/update-motd.d/
```

Then open a **new SSH connection** to verify the login display. Keep your current SSH session open until a second connection succeeds.

Check the effective SSH setting:

```bash
sudo sshd -T | grep -i printmotd
```

Check PAM MOTD integration:

```bash
grep -n 'pam_motd' /etc/pam.d/sshd
```

Ubuntu commonly uses `pam_motd` to execute dynamic MOTD scripts. `PrintMotd yes` by itself does not guarantee that `/etc/update-motd.d/` scripts are displayed if PAM MOTD integration is absent or disabled. Do not edit PAM or SSH authentication settings without understanding the server's access configuration and keeping an active recovery session.

## Configuration

### Change the welcome name

Edit the installed script:

```bash
sudo nano /etc/update-motd.d/00-ubuntu-dashboard
```

Find:

```bash
SELAMAT DATANG KEMBALI DANI
```

Replace `DANI` with the preferred display name.

### Local IP addresses

The script uses:

```bash
ip -o -4 addr show scope global
```

Each globally scoped IPv4 address is printed on its own line, along with its interface name. Loopback addresses are excluded.

### Public IP and approximate location

The script makes optional outbound HTTPS requests:

- `https://api.ipify.org` to determine the server's public IPv4 address.
- `https://ipapi.co/` to estimate a location from that public IP.

GeoIP is approximate and does not identify a person's exact physical location. The public IP is sent to these third-party services. If you do not want external requests, remove or disable the `curl` lookup section in `scripts/00-ubuntu-dashboard`.

### Services and processes

The dashboard lists up to 10 active systemd services and 5 processes sorted by CPU usage at the time the MOTD runs. This is a snapshot, not continuous real-time monitoring. Process names and service lists may vary by permissions and system configuration.

## Uninstallation

Run:

```bash
sudo bash uninstall.sh
```

This removes the custom dashboard script. It does not automatically re-enable the Ubuntu MOTD scripts that the installer disabled. To restore the previous MOTD behavior, use the backup directory printed by the installer and review/reapply the original executable permissions.

## Troubleshooting

### Dashboard does not appear on SSH login

Check that the script is executable:

```bash
ls -l /etc/update-motd.d/00-ubuntu-dashboard
```

Check PAM integration:

```bash
grep -n 'pam_motd' /etc/pam.d/sshd
```

Check SSH's effective `PrintMotd` value:

```bash
sudo sshd -T | grep -i printmotd
```

Test the script directly:

```bash
sudo bash /etc/update-motd.d/00-ubuntu-dashboard
```

### `run-parts` does not run the script

The filename must contain only permitted characters for `run-parts`; `00-ubuntu-dashboard` is valid. Ensure it is executable:

```bash
sudo chmod 0755 /etc/update-motd.d/00-ubuntu-dashboard
```

### SSH restart warning about changed unit files

A systemd warning about changed unit files is separate from MOTD display. Only if systemd reports that unit definitions changed, run:

```bash
sudo systemctl daemon-reload
```

Do not restart SSH solely to refresh the MOTD script; a new SSH login is normally sufficient. If SSH configuration was changed, validate it first with `sudo sshd -t`, keep the current session open, and test a second login before closing it.

## Repository layout

```text
ubuntu-server-ssh-dashboard/
├── README.md
├── install.sh
├── uninstall.sh
└── scripts/
    └── 00-ubuntu-dashboard
```

## License

Choose a license before publishing (for example, MIT) and add a `LICENSE` file if you want others to reuse, modify, and redistribute this project.
