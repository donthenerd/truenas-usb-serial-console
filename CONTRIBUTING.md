# Contributing to TrueNAS USB Serial Console

Thank you for considering contributing to this project! Here are some ways you can help:

## How to Contribute

### Reporting Issues

If you encounter problems or have suggestions:

1. Check if the issue already exists in [Issues](https://github.com/YOUR_USERNAME/truenas-usb-serial-console/issues)
2. If not, create a new issue with:
   - TrueNAS version
   - USB serial adapter model/chipset
   - Output of `dmesg | grep -i tty` after plugging in adapter
   - Steps to reproduce the problem
   - Error messages or unexpected behavior

### Testing on Different Hardware

We'd love to know if this works on your hardware! Please report:

- TrueNAS version tested
- USB serial adapter brand/model/chipset
- Success or failure
- Any modifications needed

### Code Contributions

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/your-feature`)
3. Make your changes
4. Test thoroughly on a TrueNAS system
5. Commit with clear messages (`git commit -am 'Add feature: description'`)
6. Push to your fork (`git push origin feature/your-feature`)
7. Open a Pull Request

### Documentation Improvements

Documentation improvements are always welcome:

- Clarify installation steps
- Add troubleshooting tips
- Document tested hardware
- Fix typos or improve wording

### Ideas for Contributions

- **Support for different chipsets:** Test and document additional USB serial adapters
- **Automated testing:** Scripts to verify configuration
- **macOS client guide:** Detailed setup for macOS users (driver installation, etc.)
- **Windows client guide:** PuTTY configuration guide
- **Raspberry Pi as serial bridge:** Using RPi as a serial console server
- **Multiple adapter support:** Configure multiple serial consoles
- **TrueNAS Core support:** Adapt for FreeBSD-based TrueNAS Core

## Development Guidelines

### Shell Script Style

- Use `#!/bin/bash` shebang
- Enable strict mode: `set -e`
- Use meaningful variable names
- Add comments for complex operations
- Check for errors and provide helpful messages

### Testing

Before submitting:

1. Test installation on a fresh TrueNAS system
2. Verify all files are created correctly
3. Test that serial console works after installation
4. Test uninstall script
5. Verify system still boots after uninstall

### Commit Messages

- Use present tense ("Add feature" not "Added feature")
- Be descriptive but concise
- Reference issue numbers when applicable

Example:
```
Add support for CH340 chipset

- Detect CH340/CH341 USB serial adapters
- Add CH340 to supported adapters list
- Update README with CH340 testing results

Fixes #123
```

## Questions?

Feel free to open an issue for questions or discussion!

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
