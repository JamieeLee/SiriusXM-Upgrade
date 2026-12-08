require('electron-squirrel-startup');
const { app, BrowserWindow, Tray, Menu, nativeImage } = require('electron');
const path = require('node:path');

const fs = require('node:fs');

// Use Windows-managed LocalState for the packaged build so Reset can clear
// the Chromium profile, cookies and cache without touching the NSIS profile.
if (process.windowsStore && process.env.LOCALAPPDATA) {
  const packageDir = path.basename(path.dirname(process.execPath));
  const match = /^([^_]+)_\d+\.\d+\.\d+\.\d+_[^_]+_[^_]*_([^_]+)$/.exec(packageDir);
  if (match && match[1] === 'JamieeLee.SiriusXMUpgrade') {
    const data = path.join(process.env.LOCALAPPDATA, 'Packages',
      match[1] + '_' + match[2], 'LocalState', 'SiriusXM');
    fs.mkdirSync(data, { recursive: true });
    app.setPath('userData', data);
    app.setPath('sessionData', data);
  }
}


let mainWindow;
let tray;
let quitting = false;

const iconPath = path.join(__dirname, 'icon.ico');

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1280,
    height: 800,
    show: true,
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: false
    }
  });

  mainWindow.removeMenu();

  mainWindow.loadURL('https://player.siriusxm.com/');

  mainWindow.once('ready-to-show', () => {
    mainWindow.show();
  });

  mainWindow.on('close', (event) => {
    if (!quitting) {
      event.preventDefault();
      mainWindow.hide();
    }
  });

  mainWindow.on('closed', () => {
    mainWindow = null;
  });
}

function createTray() {
  const icon = nativeImage.createFromPath(iconPath);
  tray = new Tray(icon);

  tray.setToolTip('SiriusXM');

  const menu = Menu.buildFromTemplate([
    {
      label: 'Open SiriusXM',
      click: () => {
        if (!mainWindow) {
          createWindow();
        } else {
          mainWindow.show();
          mainWindow.focus();
        }
      }
    },
    { type: 'separator' },
    {
      label: 'Quit SiriusXM',
      click: () => {
        quitting = true;
        app.quit();
      }
    }
  ]);

  tray.setContextMenu(menu);

  tray.on('double-click', () => {
    if (mainWindow) {
      mainWindow.show();
      mainWindow.focus();
    }
  });
}

app.whenReady().then(() => {
  if (!process.windowsStore) app.setAppUserModelId('com.jamieelee.siriusxmupgrade');
  createWindow();
  createTray();
});

app.on('before-quit', () => {
  quitting = true;
});

app.on('window-all-closed', () => {
  // Keep running in the system tray.
});

app.on('activate', () => {
  if (!mainWindow) {
    createWindow();
  } else {
    mainWindow.show();
    mainWindow.focus();
  }
});