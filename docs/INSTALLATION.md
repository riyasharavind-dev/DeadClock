# Installing DEADclock on Windows

DEADclock is distributed as a single self-contained Windows installer:

`DEADclock-Setup-<version>.exe`

No separate Flutter, Dart, or runtime downloads are required.

---

## Installation

1. Download `DEADclock-Setup-<version>.exe` from the [GitHub Releases](https://github.com/riyasharavind-dev/DeadClock/releases) page.
2. Double-click `DEADclock-Setup-<version>.exe`.
3. Follow the setup wizard:
   - Installs DEADclock into `Program Files\DEADclock`.
   - Creates a **Start Menu** shortcut.
   - Optionally creates a **Desktop** shortcut.
   - Registers DEADclock in **Windows Installed Apps** (`Settings → Apps → Installed apps`).
4. Launch DEADclock from the Finish screen or the Start Menu.

---

## Upgrading

- **In-app:** Open **Settings → Update**, click **Check for Updates**, and click **Update Now** when a newer version is available. DEADclock downloads and validates the Setup EXE, closes cleanly, and launches the installer.
- **Manual:** Download and run the newer `DEADclock-Setup-<version>.exe` directly.

All user configuration and countdown data are stored in `%APPDATA%\DEADclock\` and are preserved automatically across upgrades.

---

## Uninstallation

1. Open **Windows Settings → Apps → Installed apps** (or use **Uninstall DEADclock** in the Start Menu).
2. Select **DEADclock** and click **Uninstall**.
3. If DEADclock is currently running, the uninstaller will prompt to close it cleanly before removing application files from `Program Files`.
