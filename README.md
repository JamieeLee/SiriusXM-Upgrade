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

## Windows-managed MSIX (Windows 11)

Download the separate **SiriusXM-Windows-MSIX** artifact from [Actions](https://github.com/JamieeLee/SiriusXM-Upgrade/actions). Use either installer, not both. Uninstall the old build first if switching formats.

Extract the entire ZIP and double-click `Install-SiriusXM.cmd` as your normal Windows user. The installer shows the independent publisher certificate and requests consent before importing it into Local Computer > Trusted People (administrator approval is required). It then installs the signed MSIX for your current user. No Windows SDK, developer mode, or unsigned-package option is required.

The package is signed by the independent project, not SiriusXM. The ZIP includes only the public certificate, never the private signing key. Only install from a source you trust. To install manually, import the public certificate into Local Computer > Trusted People, then open `SiriusXM.msix` or use Add-AppxPackage.

By default, each build creates a new self-signed certificate with the same publisher subject. New builds may require trusting the new certificate; for consistent trust across releases, maintain a private signing PFX with subject `CN=JamieeLee` in repository Actions secrets `MSIX_CERTIFICATE_BASE64` and `MSIX_CERTIFICATE_PASSWORD`. Never publish the PFX or private key. If you previously installed an unsigned test package, uninstall it before switching to this signed package. To remove local certificate trust after uninstalling, remove the matching certificate by thumbprint in the Local Computer Trusted People store.

The MSIX build uses Windows-managed app data for the Electron profile and is intended to support Settings > Apps > Installed apps > SiriusXM > Advanced options (Terminate, Repair and Reset). Actual behavior needs Windows 11 testing. Reset is intended to clear login and cache.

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
# Or build the Windows-managed package (Windows SDK required):
npm run build:msix
```

The installer is written to `dist/SiriusXM-Setup.exe`. The build command uses a pinned electron-builder version through npm exec; the existing Forge configuration remains available for legacy Squirrel packaging. GitHub Actions can also build the installer without a local development environment.

## Disclaimer

This is an unofficial community project and is not affiliated with, endorsed by, or supported by SiriusXM. SiriusXM and its related trademarks belong to their respective owners.
