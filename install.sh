#!/bin/bash
#
# TrueNAS USB Serial Console Installer
# Configures USB-to-serial adapter for console access on TrueNAS Scale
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
echo "TrueNAS USB Serial Console Installer"
echo "=========================================="
echo

# Detect USB serial devices
info "Detecting USB serial devices..."
USB_DEVICES=$(ls /dev/ttyUSB* 2>/dev/null || true)

if [ -z "$USB_DEVICES" ]; then
    error "No USB serial devices found. Please plug in your USB-to-serial adapter."
fi

echo "Found USB serial device(s):"
echo "$USB_DEVICES"
echo

# If multiple devices, ask which one
DEVICE_COUNT=$(echo "$USB_DEVICES" | wc -l)
if [ "$DEVICE_COUNT" -gt 1 ]; then
    echo "Multiple devices found. Which device do you want to use?"
    select SERIAL_DEVICE in $USB_DEVICES; do
        if [ -n "$SERIAL_DEVICE" ]; then
            break
        fi
    done
else
    SERIAL_DEVICE=$USB_DEVICES
fi

info "Using device: $SERIAL_DEVICE"
echo

# Get device information
info "Getting device information..."
DEVICE_INFO=$(udevadm info --name="$SERIAL_DEVICE" --attribute-walk 2>/dev/null)

VENDOR_ID=$(echo "$DEVICE_INFO" | grep 'ATTRS{idVendor}' | head -1 | sed 's/.*=="\(.*\)"/\1/')
PRODUCT_ID=$(echo "$DEVICE_INFO" | grep 'ATTRS{idProduct}' | head -1 | sed 's/.*=="\(.*\)"/\1/')
SERIAL_NUM=$(echo "$DEVICE_INFO" | grep 'ATTRS{serial}' | head -1 | sed 's/.*=="\(.*\)"/\1/')

if [ -z "$VENDOR_ID" ] || [ -z "$PRODUCT_ID" ]; then
    error "Could not detect device vendor/product ID"
fi

echo "Device information:"
echo "  Vendor ID:  $VENDOR_ID"
echo "  Product ID: $PRODUCT_ID"
echo "  Serial:     ${SERIAL_NUM:-<not available>}"
echo

# Confirm installation
echo "This will configure serial console on $SERIAL_DEVICE"
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Installation cancelled."
    exit 0
fi

# Backup existing configs
info "Backing up existing configurations..."
BACKUP_DIR="/root/serial-console-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

[ -f /etc/default/grub.d/99-serial-console.cfg ] && cp /etc/default/grub.d/99-serial-console.cfg "$BACKUP_DIR/"
[ -f /etc/udev/rules.d/99-serial-console.rules ] && cp /etc/udev/rules.d/99-serial-console.rules "$BACKUP_DIR/"
[ -f /etc/systemd/system/serial-getty@.service.d/override.conf ] && cp /etc/systemd/system/serial-getty@.service.d/override.conf "$BACKUP_DIR/"
[ -f /root/serial-console-wrapper.sh ] && cp /root/serial-console-wrapper.sh "$BACKUP_DIR/"

info "Backups saved to: $BACKUP_DIR"

# Create GRUB configuration
info "Configuring GRUB for serial console..."
cat > /etc/default/grub.d/99-serial-console.cfg << 'EOF'
# TrueNAS USB Serial Console - GRUB Configuration
# This file enables serial console output during boot
# Note: kernel console must use ttyUSB0 (udev not available at boot time)
GRUB_TERMINAL="serial console"
GRUB_SERIAL_COMMAND="serial --unit=0 --speed=115200 --word=8 --parity=no --stop=1"
GRUB_CMDLINE_LINUX_DEFAULT="${GRUB_CMDLINE_LINUX_DEFAULT} console=tty0 console=ttyUSB0,115200n8"
EOF

# Create udev rule for persistent device name
info "Creating udev rule for persistent device name..."
UDEV_RULE="SUBSYSTEM==\"tty\", ATTRS{idVendor}==\"$VENDOR_ID\", ATTRS{idProduct}==\"$PRODUCT_ID\""
if [ -n "$SERIAL_NUM" ]; then
    UDEV_RULE="$UDEV_RULE, ATTRS{serial}==\"$SERIAL_NUM\""
fi
UDEV_RULE="$UDEV_RULE, SYMLINK+=\"ttyCONSOLE\""

cat > /etc/udev/rules.d/99-serial-console.rules << EOF
# TrueNAS USB Serial Console - Persistent Device Name
# Creates /dev/ttyCONSOLE symlink for USB serial adapter
$UDEV_RULE
EOF

# Reload udev rules
info "Reloading udev rules..."
udevadm control --reload-rules
udevadm trigger --name-match="${SERIAL_DEVICE##*/}"

# Wait for device
sleep 1

# Verify ttyCONSOLE was created
if [ ! -e /dev/ttyCONSOLE ]; then
    warn "Device /dev/ttyCONSOLE not created. You may need to unplug/replug the adapter."
else
    info "Created /dev/ttyCONSOLE -> $(readlink -f /dev/ttyCONSOLE)"
fi

# Create wrapper script
info "Creating serial console wrapper script..."
cat > /root/serial-console-wrapper.sh << 'EOF'
#!/bin/bash
# TrueNAS USB Serial Console - Wrapper Script
# Sets serial port to 115200 baud before starting TrueNAS CLI
stty -F /dev/ttyCONSOLE 115200 cs8 -cstopb -parenb -crtscts 2>/dev/null || true
exec /usr/bin/cli --menu
EOF

chmod +x /root/serial-console-wrapper.sh

# Create getty override
info "Configuring getty service..."
mkdir -p /etc/systemd/system/serial-getty@.service.d
cat > /etc/systemd/system/serial-getty@.service.d/override.conf << 'EOF'
[Service]
ExecStart=
ExecStart=/root/serial-console-wrapper.sh
StandardInput=tty
StandardOutput=tty
EOF

# Reload systemd
info "Reloading systemd..."
systemctl daemon-reload

# Enable and start service
info "Enabling serial getty service..."
systemctl enable serial-getty@ttyCONSOLE.service 2>/dev/null || true
systemctl start serial-getty@ttyCONSOLE.service

# Update GRUB
info "Updating GRUB configuration..."
update-grub

echo
echo "=========================================="
echo -e "${GREEN}Installation Complete!${NC}"
echo "=========================================="
echo
echo "Serial console is now configured on /dev/ttyCONSOLE"
echo
echo "Connection settings:"
echo "  Baud rate: 115200"
echo "  Data bits: 8"
echo "  Parity: None"
echo "  Stop bits: 1"
echo "  Flow control: None"
echo
echo "To see GRUB boot menu and kernel messages on serial console:"
echo "  - Reboot the system (optional)"
echo
echo "Current status:"
systemctl status serial-getty@ttyCONSOLE.service --no-pager | head -10
echo
info "You can now connect to the serial console!"
