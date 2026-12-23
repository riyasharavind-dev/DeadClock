# DEADclock Release & Update Workflow

Official repository: `https://github.com/riyasharavind-dev/DeadClock`

DEADclock uses **GitHub Releases** as its official application update source. A normal `git push` or commit is **never** treated as a published application update; only published GitHub Releases are detected by **Settings → Update**.

---

## How the Update Module Works

- **Version source:** Installed version is read from `pubspec.yaml` (`version: X.Y.Z+B`).
- **Release API:** Queries `https://api.github.com/repos/riyasharavind-dev/DeadClock/releases/latest` (and `/releases?per_page=10` for Update History).
- **Version comparison:** Compares the GitHub Release `tag_name` (e.g. `v1.1.0`) against the installed semantic version (e.g. `1.0.0`).
- **Windows assets:**
  - `.exe`, `.msi`, and `.msix` assets are treated as supported Windows installers (validated before launching detached).
  - `.zip` archives are downloaded and validated, and **Settings → Update** informs the user that manual installation is required.
  - Releases without a compatible Windows asset cannot be installed automatically.

---

## Repeatable Release Process

Follow these steps for every new DEADclock release:

1. **Update version in `pubspec.yaml`**
   - Bump `version: X.Y.Z+B` (e.g. `1.0.0+1` → `1.1.0+2`).
   - Commit the version bump cleanly without unrelated files.

2. **Prepare release notes**
   - Summarize user-facing changes, bug fixes, and any Windows asset/installer notes.
   - Do not claim an automatic installer is available unless an actual `.exe`, `.msi`, or `.msix` installer is attached.

3. **Create a semantic version Git tag**
   - Tag format: `vX.Y.Z` (must match `pubspec.yaml` `X.Y.Z`).
   - Never overwrite or force-update an existing release tag.
   ```powershell
   git tag -a vX.Y.Z <commit-sha> -m "DEADclock vX.Y.Z"
   ```

4. **Build the Windows release package (when authorized)**
   - Build on Windows:
     ```powershell
     flutter build windows --release
     ```
   - Package the compiled output from `build\windows\x64\runner\Release\` into a real archive (`.zip`) or Windows installer (`.exe` / `.msi` / `.msix`).
   - Never attach empty, placeholder, or source-only archives as an application release asset.

5. **Push tag and publish the GitHub Release**
   - Push the tag only when ready to publish:
     ```powershell
     git push origin vX.Y.Z
     ```
   - Create the GitHub Release on `https://github.com/riyasharavind-dev/DeadClock/releases` targeting tag `vX.Y.Z`, attach the Windows release asset, paste the release notes, and publish.
   - If using the `.github/workflows/release.yml` workflow, pushing a `vX.Y.Z` tag builds the Windows release package and creates a draft GitHub Release ready for review and publishing.

6. **Verify in DEADclock**
   - Open **Settings → Update** and click **Check for Updates** to confirm the new version, release notes, date, and download/install status appear as expected.

---

## Release Rules

- Do not treat normal commits or pushes as published updates.
- Do not publish fake or empty packages.
- Do not claim an update is automatically installable without a valid Windows installer asset.
- Do not overwrite existing release tags or force-push Git history.
