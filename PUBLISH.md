# Publishing to GitHub

## Steps to Publish

1. **Create a new repository on GitHub:**
   - Go to https://github.com/new
   - Repository name: `truenas-usb-serial-console`
   - Description: `Enable serial console on TrueNAS Scale using USB-to-serial adapters`
   - Public repository
   - DO NOT initialize with README (we already have one)
   - Click "Create repository"

2. **Link your local repo to GitHub:**
   ```bash
   cd ~/claude/repos/truenas-usb-serial-console
   git remote add origin https://github.com/YOUR_USERNAME/truenas-usb-serial-console.git
   git push -u origin main
   ```

3. **Update README.md with your GitHub username:**
   - Replace `YOUR_USERNAME` in the install commands with your actual GitHub username
   - Commit and push:
     ```bash
     git add README.md
     git commit -m "Update README with GitHub username"
     git push
     ```

4. **Add topics to your repo (on GitHub website):**
   - Go to your repository page
   - Click the gear icon next to "About"
   - Add topics: `truenas`, `serial-console`, `usb-serial`, `truenas-scale`

5. **Create a release (optional but recommended):**
   - Go to your repo → Releases → Create a new release
   - Tag version: `v1.0.0`
   - Release title: `v1.0.0 - Initial Release`
   - Description: Copy from README features section
   - Publish release

## After Publishing

### Share it!

Consider sharing on:
- TrueNAS forums
- Reddit r/truenas
- Hacker News (Show HN)
- Your blog/social media

### Enable GitHub Issues

Issues are enabled by default - this allows users to report problems or suggest improvements.

### Enable GitHub Discussions (optional)

Great for Q&A and community discussion:
- Settings → Features → Discussions → Enable

## Maintenance

### Responding to Issues

- Be helpful and friendly
- Ask for logs/details when needed
- Close issues when resolved

### Accepting Pull Requests

1. Review the code changes
2. Test if possible
3. Request changes if needed
4. Merge when ready
5. Thank the contributor!

### Versioning

Use semantic versioning (MAJOR.MINOR.PATCH):
- MAJOR: Breaking changes
- MINOR: New features (backward compatible)
- PATCH: Bug fixes

Example:
- v1.0.0 - Initial release
- v1.0.1 - Fix typo in install script
- v1.1.0 - Add support for new chipset
- v2.0.0 - Rewrite for TrueNAS Core (breaking change)

## License

This project uses the MIT License, which is:
- Permissive
- Allows commercial use
- Allows modification
- Allows distribution
- Requires attribution

Perfect for open source tools like this!
