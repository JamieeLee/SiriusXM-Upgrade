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

Download `SiriusXM-Setup.exe` from the [Releases page](https://github.com/JamieeLee/SiriusXM-Upgrade/releases) and run the installer.

A SiriusXM account and subscription may be required to access content.

## Development

Requirements:
- Node.js
- npm

Clone the repository, install dependencies, and launch the app:

```powershell
git clone https://github.com/JamieeLee/SiriusXM-Upgrade.git
cd SiriusXM-Upgrade
npm install
npx electron-forge start
```

To package the application and create the Windows installer:

```powershell
npx electron-forge package
npx electron-forge make
```

## Disclaimer

This is an unofficial community project and is not affiliated with, endorsed by, or supported by SiriusXM. SiriusXM and its related trademarks belong to their respective owners.
