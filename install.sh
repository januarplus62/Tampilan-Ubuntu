#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
    echo "Run as root: sudo bash install.sh"
    exit 1
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="${SCRIPT_DIR}/scripts/00-ubuntu-dashboard"
DEST="/etc/update-motd.d/00-ubuntu-dashboard"
BACKUP_DIR="/root/ubuntu-motd-backup-$(date +%Y%m%d-%H%M%S)"

if [[ ! -f "$SOURCE" ]]; then
    echo "Dashboard script not found: $SOURCE"
    exit 1
fi

mkdir -p "$BACKUP_DIR"
if [[ -d /etc/update-motd.d ]]; then
    cp -a /etc/update-motd.d "$BACKUP_DIR/"
fi
if [[ -f /etc/pam.d/sshd ]]; then
    cp -a /etc/pam.d/sshd "$BACKUP_DIR/sshd-pam"
fi
if [[ -f /etc/ssh/sshd_config ]]; then
    cp -a /etc/ssh/sshd_config "$BACKUP_DIR/sshd_config"
fi

install -o root -g root -m 0755 "$SOURCE" "$DEST"

# Disable common Ubuntu MOTD scripts to avoid duplicate/default messages.
# This does not disable updates, services, or security features.
for file in \
    00-header 10-help-text 50-motd-news 85-fwupd \
    90-updates-available 91-contract-ua-esm-status \
    91-release-upgrade 92-unattended-upgrades 95-hwe-eol \
    98-fsck-at-reboot 98-reboot-required
do
    if [[ -f "/etc/update-motd.d/$file" ]]; then
        chmod -x "/etc/update-motd.d/$file"
    fi
done

echo
echo "Dashboard installed: $DEST"
echo "Backup saved in: $BACKUP_DIR"
echo
echo "Test the dashboard with:"
echo "  run-parts /etc/update-motd.d/"
echo
echo "Check PAM MOTD configuration:"
echo "  grep -n 'pam_motd' /etc/pam.d/sshd"
echo
echo "Check SSH effective setting:"
echo "  sudo sshd -T | grep -i printmotd"
echo
echo "Note: The dashboard is normally displayed by pam_motd on SSH login."
echo "Do not change SSH/PAM authentication settings without a separate active session."
