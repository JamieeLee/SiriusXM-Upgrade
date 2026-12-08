# SiriusXM 

An unofficial Electron-based Windows desktop wrapper for the SiriusXM web player.

## Features

- Dedicated desktop window for the SiriusXM web player
- System tray menu with **Open SiriusXM** and **Quit SiriusXM**
- Closing the window hides it in the system tray
- Start Menu and desktop shortcuts
- Clean window without the default Electron menu bar
- Built with Electron 44.7.0

## Installation

Download `SiriusXM-Setup.exe` from a successful [Windows installer build](https://github.com/JamieeLee/SiriusXM-Upgrade/actions) (unzip the Actions artifact first). The [Releases page](https://github.com/JamieeLee/SiriusXM-Upgrade/releases) also contains the original Squirrel installer.

The new NSIS installer provides a setup wizard, installation location and user/all-users options, progress, shortcuts, and an uninstaller. If you installed the old Squirrel build, quit it from the system tray and uninstall it from Windows Settings before installing the new version. The two installers do not share an upgrade mechanism. The installer is unsigned; Windows may show a SmartScreen warning.

A SiriusXM account and subscription may be required to access content.

## Development

Requirements:
- Node.js
- npm

Clone the repository, install dependencies, and launch the app:

```powershell
git clone https://github.com/JamieeLee/SiriusXM-Upgrade.git
cd SiriusXM-Upgrade
npm ci
npm start
```

To build the 64-bit Windows NSIS installer on Windows:

```powershell
npm run build:windows
```

The installer is written to `dist/SiriusXM-Setup.exe`. The build command uses a pinned electron-builder version through npm exec; the existing Forge configuration remains available for legacy Squirrel packaging. GitHub Actions can also build the installer without a local development environment.

## Disclaimer

This is an unofficial community project and is not affiliated with, endorsed by, or supported by SiriusXM. SiriusXM and its related trademarks belong to their respective owners.
