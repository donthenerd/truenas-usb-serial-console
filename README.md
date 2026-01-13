# TrueNAS USB Serial Console

Enable serial console access on TrueNAS Scale using USB-to-serial adapters. TrueNAS's built-in serial console configuration only supports motherboard serial ports (`ttyS0`), but this solution enables USB serial adapters for systems without built-in serial ports.

## Why This Exists

TrueNAS Scale's System → Advanced → Serial Console setting only works with motherboard RS-232 ports. Many modern servers and custom builds use USB-to-serial adapters instead. This project provides the configuration needed to enable serial console on USB serial devices.

## Features

- ✅ Serial console on USB-to-serial adapters
- ✅ GRUB boot menu visible on serial console
- ✅ Kernel boot messages on serial console
- ✅ TrueNAS CLI menu automatically launches
- ✅ Persistent device naming (works regardless of USB port)
- ✅ Boots normally even when serial cable is disconnected
- ✅ Configuration designed to survive TrueNAS upgrades

## Prerequisites

- TrueNAS Scale (tested on 25.10.1)
- USB-to-serial adapter plugged into TrueNAS system
- Serial terminal on client system (screen, minicom, PuTTY, etc.)
- Null modem cable/adapter connecting the two systems

## Supported USB Serial Adapters

This should work with most USB-to-serial adapters that use Linux kernel drivers:
- Prolific PL2303
- FTDI FT232
- CH340/CH341
- CP2102

The adapter must show up as `/dev/ttyUSB0` or similar when plugged in.

## Installation

1. **Plug in your USB-to-serial adapter** to the TrueNAS system

2. **Identify the device:**
   ```bash
   ls -la /dev/ttyUSB*
   ```

   You should see `/dev/ttyUSB0` (or similar).

3. **Get your adapter's serial number:**
   ```bash
   udevadm info --name=/dev/ttyUSB0 --attribute-walk | grep -E 'ATTRS{serial}|ATTRS{idVendor}|ATTRS{idProduct}' | head -3
   ```

   Note the `idVendor`, `idProduct`, and `serial` values.

4. **Download and run the install script:**
   ```bash
   wget https://raw.githubusercontent.com/YOUR_USERNAME/truenas-usb-serial-console/main/install.sh
   chmod +x install.sh
   ./install.sh
   ```

5. **Reboot to enable GRUB serial console** (optional but recommended to see boot messages)

## What Gets Configured

The installation script creates/modifies these files:

1. **`/etc/default/grub.d/99-serial-console.cfg`**
   - Enables serial output in GRUB bootloader
   - Shows boot menu and kernel messages on serial console

2. **`/etc/udev/rules.d/99-serial-console.rules`**
   - Creates persistent device name `/dev/ttyCONSOLE`
   - Identifies your specific adapter by serial number

3. **`/etc/systemd/system/serial-getty@.service.d/override.conf`**
   - Configures getty service to launch TrueNAS CLI on serial console

4. **`/root/serial-console-wrapper.sh`**
   - Sets baud rate to 115200 before starting CLI
   - Disables hardware flow control for compatibility

5. **`serial-getty@ttyCONSOLE.service`**
   - Systemd service enabled to auto-start on boot

## Connecting from Your Client

### Linux/macOS with screen

```bash
screen /dev/ttyUSB0 115200
# or
screen /dev/cu.usbserial 115200  # macOS device name may vary
```

Press `Ctrl-A` then `k` to exit screen.

### Windows with PuTTY

1. Open PuTTY
2. Connection type: Serial
3. Serial line: COM3 (or appropriate COM port)
4. Speed: 115200
5. Click Open

### Settings

- **Baud rate:** 115200
- **Data bits:** 8
- **Parity:** None
- **Stop bits:** 1
- **Flow control:** None (disabled)

## Usage

Once connected, you'll see the TrueNAS CLI menu (same as running `cli --menu` via SSH).

**What you can do:**
- Access system when network/SSH is down
- Watch boot messages during upgrades
- Emergency recovery access
- Monitor system during critical operations
- Configure network settings when locked out

**Boot messages:**
After rebooting, you'll see:
1. GRUB boot menu (10 second timeout)
2. Kernel boot messages
3. TrueNAS CLI menu when system is ready

## Uninstallation

```bash
wget https://raw.githubusercontent.com/YOUR_USERNAME/truenas-usb-serial-console/main/uninstall.sh
chmod +x uninstall.sh
./uninstall.sh
```

This removes all configuration files and disables the serial console.

## FAQ

**Q: Does this work with TrueNAS Core?**
A: This is designed for TrueNAS Scale. TrueNAS Core (FreeBSD-based) would need different configuration.

**Q: Will this survive TrueNAS upgrades?**
A: Mostly yes. The configuration is in separate files that shouldn't be touched by upgrades. Verify after major upgrades.

**Q: Can I use the TrueNAS Web UI serial console setting instead?**
A: No. The built-in setting only supports motherboard serial ports (`ttyS0`, `ttyS1`, etc), not USB serial adapters.

**Q: Do I need to plug into the same USB port?**
A: No. The udev rule identifies your adapter by serial number, so it works in any USB port.

**Q: Will TrueNAS boot if the serial cable isn't connected?**
A: Yes. The serial console is just an output device. The system boots normally whether connected or not.

**Q: What if I have multiple USB serial adapters?**
A: The udev rule identifies your specific adapter by vendor ID, product ID, and serial number. Other adapters will show up as `/dev/ttyUSB1`, etc.

**Q: Why not just use IPMI/iLO/iDRAC serial-over-LAN?**
A: This is for systems that don't have IPMI or when you want a direct hardware connection independent of network.

## Troubleshooting

**No device at /dev/ttyUSB0:**
- Check `dmesg | tail` after plugging in adapter
- Run `lsusb` to verify adapter is detected
- Some adapters may need kernel modules loaded

**No output on serial console:**
- Verify baud rate matches on both sides (115200)
- Check null modem cable wiring (TX↔RX, GND connected)
- Try disabling hardware flow control on client
- Run `echo "TEST" > /dev/ttyCONSOLE` on TrueNAS to verify connection

**Service not starting:**
```bash
systemctl status serial-getty@ttyCONSOLE.service
journalctl -u serial-getty@ttyCONSOLE.service -n 50
```

## Contributing

Contributions welcome! Please open an issue or PR if you:
- Test on different TrueNAS versions
- Support additional USB serial chipsets
- Improve installation/compatibility
- Fix bugs or improve documentation

## License

MIT License - see LICENSE file

## Credits

Developed for systems without motherboard serial ports that need console access to TrueNAS Scale.

Hardware tested:
- Prolific PL2303 USB-to-serial adapter
- TrueNAS Scale 25.10.1 (Goldeye)
- Null modem cable connection
