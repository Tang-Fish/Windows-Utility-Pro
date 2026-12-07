# Windows Utility Pro 3.2

A modular Windows desktop utility built with Windows PowerShell 5.1 and Windows Forms.

## Run

1. Extract the ZIP to a normal folder such as `Documents\Programming\WinUtilPro`.
2. Open the extracted `WindowsUtilityPro` folder.
3. Double-click `Run-WindowsUtilityPro.bat`.

## Run the static checks

Open Windows PowerShell 5.1 in the project folder and run:

```powershell
.\Tools\Test-Project.ps1
```

The test checks required files and parses every PowerShell script for syntax errors. It does not prove that every Windows command succeeds on every PC.

## Project structure

- `WindowsUtilityPro.ps1`: application entry point
- `Modules\`: settings, theme, logging, system information, task execution, shared controls and navigation
- `Screens\`: one PowerShell file per page
- `Tools\Test-Project.ps1`: static project and PowerShell syntax checks
- `Run-WindowsUtilityPro.bat`: launcher

## Screens

Dashboard, App Installer, Updates, Uninstaller, Startup Apps, Processes, Services, Cleanup, Network, Diagnostics, Tweaks, Settings and Activity Log.

## Requirements

- Windows 10 or Windows 11
- Windows PowerShell 5.1
- WinGet / App Installer for package search and updates

## Important implementation note

The current task runner executes PowerShell actions synchronously on the UI thread. This deliberately avoids the PowerShell runspace/thread errors encountered in earlier builds. Long WinGet, SFC or DISM operations can temporarily make the window appear busy. A separate-process asynchronous task runner should be added only after it is tested on the target Windows version.

Some operations require administrator permissions. The application does not change the machine-wide execution policy.

## Verification status

The source has been reviewed and defensive error handling has been improved. This build has **not** been executed in Windows Forms in this environment. Run `Tools\Test-Project.ps1` on the target PC and test each feature before relying on system-changing actions.
