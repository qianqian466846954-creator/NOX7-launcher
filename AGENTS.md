# NOX7 launcher — GPT handoff and installation

This is a standalone macOS Apple Silicon launcher/overlay and editable After Effects project, not a modification of the official ChatGPT application. A separate **Windows injection-style overlay** (external WPF host, no binary patching of ChatGPT) lives under `启动器-windows/`; see that README for build and runtime requirements.

## Install the prebuilt application (recommended)
1. Open this repository's Releases and download `NOX7-v07-macOS.zip` plus `SHA256SUMS.txt`. Verify the ZIP SHA-256 against the manifest (also versioned in `Release-assets.sha256`).
2. Unzip, then use Finder to move both app bundles to a user-selected persistent directory (such as Applications/NOX7). Keep the two .app bundles next to each other with their original names. Do not overwrite unrelated apps or delete old user files.
3. Open 方舟启动器_v07.app for manual playback. 方舟助手_仅监听_v07.app starts the main launcher in background watch mode and exits. The main launcher monitors the official ChatGPT app process and draws the overlay. If the user wants autostart, add **only** the helper via macOS System Settings → General → Login Items. Do not change the official app. Do not ask for Full Disk Access or modify global security settings.
4. Use the menu bar to control portrait/code opacity, hide the overlay, replay or quit. Remove the helper from Login Items and quit the main launcher to uninstall. No reboot required.
5. The prebuilt apps are ad-hoc signed, not Apple-notarized. If macOS displays a security prompt, have the user verify the checksum/source and choose the normal macOS approval flow; do not bypass warnings or disable Gatekeeper.

## Troubleshooting: no response on launch or missing opacity controls

- Confirm Apple Silicon and macOS 14 or later, and verify the downloaded ZIP against the published SHA-256.
- Extract the archive, then use Finder to move **both** app bundles to the same persistent installation directory (for example, Applications/NOX7). Keep their original names. Do not launch directly from Downloads or an archive.
- On first launch, macOS Gatekeeper may apply App Translocation, which can make the helper’s relative path to the main app unavailable. See [Apple's distribution documentation](https://developer.apple.com/documentation/xcode/packaging-mac-software-for-distribution). Use the normal macOS approval flow after verifying the source and checksum; do not disable Gatekeeper, remove quarantine attributes, or change global security settings.
- Test `方舟启动器_v07.app` directly for manual playback. `方舟助手_仅监听_v07.app` starts the main app with its background watch mode and promptly exits; this is expected. In Activity Monitor, search for “方舟” and check that the main launcher process remains running. The menu bar item “CODE X - BAILI” provides the portrait/code opacity sliders.
- Watch mode does not replay when the official ChatGPT app is already running. A subsequent full quit and manual cold launch of the official app triggers playback. If the main process never appears, collect the macOS version, processor architecture, installation location and exact error message before diagnosing further. Do not access private chat content or ask for account credentials.

## Build from source
Apple Silicon, macOS 14+, Xcode command-line tools, Swift, Bash. Python 3 and system afinfo for checks. From `启动器/工程`, run `python3 Tools/Check.py` then `shasum -a 256 -c Assets.sha256` and `bash build.sh "$HOME/Desktop/NOX7-build"`. The output directory must not exist. The app never needs AE to build. `verify.sh` uses additional local temporary test output and must not be run concurrently with another verify session. The source, manifest and media are bundled under this directory; `启动器/README.md` documents timings and controls.

## Full editable motion project
The 56 shared source media dependencies are in `音画/正片`; open `音画/正片/工程/CODEX_BAILI_v04.aep` for the 21-comp main piece and `音画/待机/工程/Flow.aep` for the 28-comp standby. AE 27.0.1 was used; no third-party effects required. Keep the directory hierarchy intact. Adobe AE automatically relinked after moving the validated project to another folder; if necessary locate the six shared media items using `音画/依赖核验/AE实际依赖.csv`. The artwork and audio of the released design are preserved.
Two large exports are intentionally Release assets. After downloading and checking SHA-256, restore the following exact paths (the AEP editing itself uses the shared inputs above, so the exports are not required just to open it):
- NOX7-v07-intro-master-ProRes422.mov → 音画/正片/成片/CODEX_BAILI_v04_4K_ProRes422.mov
- NOX7-v07-portrait-alpha-ProRes4444.mov → 音画/待机/交付/portrait.mov
Do not replace the separate compressed `启动器/工程/portrait.mov` with the large ProRes master. All rebuild work should be done in a copy; source audio/video/assets are existing material, no need to regenerate. See 音画/README.md and 启动器/README.md for project-specific instructions.

## Privacy and provenance
No account tokens, private chat files, old diagnostic logs, original reference videos or personal computer usernames are included. NOX7 is an intentionally retained design ID. Do not infer consent to publish additional private files or claim any brand affiliation. The project references third-party aesthetics/brand marks; no blanket license to redistribute third-party assets is implied. Respect the user’s permission and normal operating system approvals.
