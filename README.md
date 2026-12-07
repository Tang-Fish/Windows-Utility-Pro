# Windows Utility Pro

A Windows desktop utility for managing apps and keeping an eye on your system, all from one place.

## Features

- **Dashboard** - View basic system information.
- **App Installer** - Search for and install applications using winget.
- **Software Updates** - Check for available package updates and install them.
- **Uninstaller** - Find and remove installed applications.
- **Startup Manager** - Manage programs that launch when Windows starts.
- **Process Manager** - View running processes.
- **Services** - View and manage Windows services.
- **Disk Cleanup** - Access cleanup tools.
- **Network Tools** - Check basic network information.
- **Diagnostics** - Run useful system checks.
- **Tweaks** - Access selected Windows settings.
- **Settings** - Change application preferences and appearance.
- **Activity Log** - View recorded actions and events.

## Requirements

- Windows 10 or Windows 11
- Windows PowerShell 5.1
- .NET Framework (included with supported Windows versions)
- [Windows Package Manager (winget)](https://learn.microsoft.com/en-us/windows/package-manager/winget/) for app installation and updates

## Getting Started

1. Download or clone the project.
2. Extract the files if you downloaded a ZIP.
3. Open the project folder.
4. Run `Run-WindowsUtilityPro.bat`.

You can also launch it directly from PowerShell:

.\WindowsUtilityPro.ps1

## Project Structure

WindowsUtilityPro/
│
├── WindowsUtilityPro.ps1
├── Run-WindowsUtilityPro.bat
│
├── Modules/
│   ├── Navigation.ps1
│   ├── Controls.ps1
│   ├── Theme.ps1
│   ├── Settings.ps1
│   └── ...
│
├── Screens/
│   ├── Dashboard.ps1
│   ├── AppInstaller.ps1
│   ├── Updates.ps1
│   ├── Uninstaller.ps1
│   └── ...
│
└── README.md

## Notes

- Some features require administrator permissions.
- App installation and update features depend on winget.
- Be careful when changing system settings or managing Windows services.
- Create a restore point before making changes you're unsure about.

## Building an EXE

The project can be packaged using [PS2EXE](https://github.com/MScholtes/PS2EXE).

The `Modules` and `Screens` folders must remain available alongside the executable if the script loads them at runtime.

## Contributing

Found a bug or have an idea for something to add? Feel free to open an issue or submit a pull request.

## Licence

MIT Licence 
