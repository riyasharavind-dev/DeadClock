# DEADclock v1.0.0

**Commit:** `cf86557`  
**Tag:** `v1.0.0`

## What's New

- **Windows System Tray Integration**
  - DEADclock now runs as a background desktop application with a persistent icon in the Windows system tray (notification area).
  - Left-clicking the tray icon opens or brings the Settings window to the foreground.
  - Right-clicking the tray icon provides **Open Settings**, **Show Clock / Hide Clock**, and **Exit DEADclock**.
- **Taskbar & Window Behavior**
  - The floating countdown widget remains visible on the desktop without displaying a separate Windows taskbar icon.
  - The Settings window opens as a separate window with a normal taskbar entry that disappears when Settings is closed, while the countdown widget continues running.
  - Enforces a single DEADclock instance so only one tray icon is created.

## Windows Package Notice

- No Windows installer (`.exe` / `.msi` / `.msix`) is attached to this release tag yet. Automatic in-app installation requires attaching a built Windows installer asset when publishing the release on GitHub.
