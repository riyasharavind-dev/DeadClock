# DEADclock Release & Update Workflow

Official repository: `https://github.com/riyasharavind-dev/DeadClock`

DEADclock uses **GitHub Releases** as its official application update source and distributes a single self-contained Windows installer (`DEADclock-Setup-<version>.exe`) built with **Flutter Windows Release** and **Inno Setup 6**.

A normal `git push` or commit is **never** treated as a published application update; only published (non-draft) GitHub Releases are detected by **Settings → Update**.

---

## How the In-App Update System Works

- **Version source:** Installed version is read from `pubspec.yaml` (`version: X.Y.Z+B`).
- **Release API:** Queries `https://api.github.com/repos/riyasharavind-dev/DeadClock/releases/latest` (and `/releases?per_page=10` for Update History).
- **Version comparison:** Semantic version comparison handles multi-digit versions such as `1.0.9` vs `1.0.10` and `v`-prefixed tags (`v1.1.0`).
- **Asset selection & verification:**
  - Selects only the single Windows Setup EXE (`DEADclock-Setup-<version>.exe` or `.exe` installer).
  - Never treats `.zip` archives as installers and never installs draft/unpublished releases.
  - Validates downloaded file size and PE (`MZ`) header before launching the installer detached and closing the running app.

---

## Repeatable Release Process

1. **Update version in `pubspec.yaml`**
   - Bump `version: X.Y.Z+B` (e.g. `1.0.0+1` → `1.0.1+2`).
   - Commit the version bump cleanly without unrelated files.

2. **Create and push a semantic version tag**
   - Tag format: `vX.Y.Z` (matching `pubspec.yaml` `X.Y.Z`).
   - Never overwrite or force-update an existing release tag.
   ```powershell
   git tag -a vX.Y.Z <commit-sha> -m "DEADclock vX.Y.Z"
   git push origin vX.Y.Z
   ```

3. **Automated GitHub Actions Build**
   - Pushing `vX.Y.Z` triggers `.github/workflows/release.yml` on `windows-latest`:
     1. Checks out the repository.
     2. Sets up Flutter (`stable`, `x64`).
     3. Runs `flutter pub get` and `flutter build windows --release`.
     4. Installs Inno Setup 6 and builds `build/installer/DEADclock-Setup-<version>.exe` using `installer/deadclock.iss`.
     5. Creates a **Draft GitHub Release** with generated release notes and attaches only `DEADclock-Setup-<version>.exe`.

4. **Review and Publish**
   - Open the Draft Release on GitHub, verify the release notes and `DEADclock-Setup-<version>.exe` asset, and publish manually.

5. **Local Installer Build (Optional)**
   ```powershell
   flutter build windows --release
   & "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" "/DAppVersion=1.0.0" "installer\deadclock.iss"
   ```
   Output: `build\installer\DEADclock-Setup-1.0.0.exe`.
