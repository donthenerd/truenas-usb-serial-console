#!/bin/bash
#
# TrueNAS USB Serial Console Uninstaller
# Removes USB serial console configuration
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

error() {
    echo -e "${RED}ERROR: $1${NC}" >&2
    exit 1
}

info() {
    echo -e "${GREEN}INFO: $1${NC}"
}

warn() {
    echo -e "${YELLOW}WARNING: $1${NC}"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    error "This script must be run as root"
fi

echo "=========================================="
echo "TrueNAS USB Serial Console Uninstaller"
echo "=========================================="
echo

# Check if anything is installed
if [ ! -f /etc/default/grub.d/99-serial-console.cfg ] && \
   [ ! -f /etc/udev/rules.d/99-serial-console.rules ] && \
   [ ! -f /root/serial-console-wrapper.sh ]; then
    warn "Serial console configuration not found. Nothing to uninstall."
    exit 0
fi

echo "This will remove all USB serial console configuration."
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Uninstallation cancelled."
    exit 0
fi

# Stop and disable service
if systemctl is-enabled serial-getty@ttyCONSOLE.service &>/dev/null; then
    info "Stopping and disabling serial getty service..."
    systemctl stop serial-getty@ttyCONSOLE.service || true
    systemctl disable serial-getty@ttyCONSOLE.service || true
fi

# Remove configuration files
info "Removing configuration files..."

if [ -f /etc/default/grub.d/99-serial-console.cfg ]; then
    rm -f /etc/default/grub.d/99-serial-console.cfg
    info "Removed GRUB configuration"
fi

if [ -f /etc/udev/rules.d/99-serial-console.rules ]; then
    rm -f /etc/udev/rules.d/99-serial-console.rules
    info "Removed udev rule"
fi

if [ -d /etc/systemd/system/serial-getty@.service.d ]; then
    rm -rf /etc/systemd/system/serial-getty@.service.d
    info "Removed systemd service override"
fi

if [ -f /root/serial-console-wrapper.sh ]; then
    rm -f /root/serial-console-wrapper.sh
    info "Removed wrapper script"
fi

# Reload udev rules
info "Reloading udev rules..."
udevadm control --reload-rules

# Reload systemd
info "Reloading systemd..."
systemctl daemon-reload

# Update GRUB
info "Updating GRUB configuration..."
update-grub

echo
echo "=========================================="
echo -e "${GREEN}Uninstallation Complete!${NC}"
echo "=========================================="
echo
info "USB serial console configuration has been removed."
echo
warn "Note: Backup files may still exist in /root/serial-console-backup-*/"
