#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
    echo "Run as root: sudo bash uninstall.sh"
    exit 1
fi

rm -f /etc/update-motd.d/00-ubuntu-dashboard

echo "Removed the custom Ubuntu dashboard."
echo "Ubuntu MOTD scripts were not automatically re-enabled."
echo "To restore the default MOTD, inspect backups under /root/ubuntu-motd-backup-*/"
echo "and restore the relevant executable permissions/configuration manually."
