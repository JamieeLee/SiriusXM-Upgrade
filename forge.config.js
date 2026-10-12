module.exports = {
  packagerConfig: {
    name: 'SiriusXM',
    executableName: 'SiriusXM',
    icon: './icon',
    appCopyright: 'SiriusXM Radio Inc.'
  },
  makers: [
    {
      name: '@electron-forge/maker-squirrel',
      config: {
        name: 'SiriusXM',
        createStartMenuShortcut: true,
        shortcutFolderName: 'SiriusXM',
        setupExe: 'SiriusXM-Setup.exe',
        setupIcon: './icon.ico',
        noMsi: true
      }
    }
  ]
};