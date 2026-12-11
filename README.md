<p align="center">
  <img src="assets/brand/buddi-icon-192.png" width="96" alt="buddi">
</p>

# buddi

A small productivity companion in your **macOS** menu bar or **Windows** system tray: quick notes, clipboard history, a system monitor, a screen and audio recorder and a few utilities. Written in Rust, using each system's own controls.

buddi is the panel from [blankr.](https://github.com/sabiqsabry/blankr) as an app of its own, without the text editor. The two share their code, so they get the same improvements.

[![buddi video: one click in the menu bar opens quick notes, clipboard history, a system monitor, screen and audio recording, and utilities](docs/media/buddi-launch.jpg)](docs/media/buddi-launch.mp4)

<sub>▶ [Watch the 40-second video (MP4)](docs/media/buddi-launch.mp4).</sub>

## Download and install

| Your computer | Download |
|---|---|
| **Mac**, macOS 13 or later, Apple silicon or Intel | [buddi-macOS-universal.dmg](https://github.com/sabiqsabry/buddi/releases/latest/download/buddi-macOS-universal.dmg) |
| **Windows** 10 or 11, x64 (Arm PCs need Windows 11, which runs it by emulation) | [buddi-Windows-x64-Setup.exe](https://github.com/sabiqsabry/buddi/releases/latest/download/buddi-Windows-x64-Setup.exe) |
| Windows, without installing, x64 | [buddi-Windows-x64-portable.zip](https://github.com/sabiqsabry/buddi/releases/latest/download/buddi-Windows-x64-portable.zip) |

[All releases and checksums](https://github.com/sabiqsabry/buddi/releases)

**Install.** macOS: open the disk image and drag **buddi** into Applications. Windows: run the installer (your account only, no administrator rights), or unpack the portable zip.

If you use blankr., you already have this panel inside it and don't need buddi.

**First launch.** The builds are not signed with a paid developer certificate, so both systems warn once.

- macOS: open **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.
- Windows: in the blue SmartScreen box click **More info → Run anyway**.

## The panel

Click the buddi icon to open it. It closes when you click the icon again, press Esc, click anywhere outside it, click another menu bar or tray item, or switch to another program. Closing only hides it, so recording and the other tools keep going.

| Tab | What it does |
|---|---|
| **Quick Notes** | Notes that save as you type. |
| **Clipboard History** | Searchable history of text, images and files, with pins, limits and excluded apps. Off until you turn it on. |
| **Recorder** | Record your screen (all of it or an area) to an MP4, or your voice to an M4A, straight to your Desktop. |
| **System Monitor** | Processor, memory, network, storage, graphics, battery, temperature and system details, with gauges and live charts. It reads the computer only while you are looking. |
| **App Manager** | Running apps with their memory use (an app's helper processes are counted together), plain Quit and confirmed Force Quit. An optional **Quit Apps on Close** switch (macOS, off by default) quits an app when its last window closes, with a list of apps to keep running. |
| **Cleaner** | Uninstall apps together with their leftover files, and clear caches, old logs, crash reports, temporary files and the Trash. You review everything first; items go to the Trash, and nothing runs until you press Scan. |
| **Other** | **Keep Awake** stops the screen turning off and the computer sleeping on its own. **Cleaning Mode** switches the keyboard (and optionally the pointer) off for up to five minutes while you wipe them. |

| Default shortcut | macOS | Windows |
|---|---|---|
| Clipboard history | ⌃⇧⌘V | Ctrl+Alt+Shift+V |
| Quick notes | ⌃⇧⌘N | Ctrl+Alt+Shift+N |

In clipboard history: click an entry (or press Return, or ⌘1–9 / Ctrl+1–9) and it is pasted where you were typing; arrows to move, ⌥Return / Alt+Enter to paste, ⌥P / Alt+P to pin. To only copy, switch off **Paste straight away after choosing** in the settings, or use **Copy** in an entry's menu. (Updating keeps the choice you had.)

**Cleaning Mode ends** when you hold both ⌘ keys (macOS) or both Shift keys (Windows) for three seconds, when its time runs out, or when the screen locks or sleeps.

## Recorder

The **Recorder** tab records one of two things: **Screen Recording** or **Audio Recording**. It remembers which you used last.

### Screen Recording

1. Open the **Recorder** tab and choose **Screen Recording**. Then choose **Entire screen** or **Selected area**, and the display if you have more than one.
2. Click **Record** (or **Select area**, drag a rectangle, then press Return / Enter).
3. Pause or stop from the panel, from the timer in the macOS menu bar, or from the small floating bar and tray icon on Windows.
4. The video is on your Desktop, named like `buddi recording 2026-11-30 at 14.05.09.mp4`.

There are no settings: videos are H.264 MP4 at 30 frames a second, up to **1440p** (smaller screens and areas are not enlarged), **without sound**. The panel and its controls are left out of the video. A recording is saved if you quit, lock the screen or the computer sleeps, and one cut off by a crash is recovered, all but its last few seconds, the next time buddi starts. If a video can't be saved (a full disk, for example), the recording is kept and saving is tried again at the next start. Recording uses the system's own screen capture and video encoder (in hardware where the computer has it), and nothing runs when you are not recording.

### Audio Recording

1. Open the **Recorder** tab, choose **Audio Recording** and click **Record**. The first time, your computer may ask you to allow the microphone.
2. The panel shows the time and the microphone's level. **Pause**, **Resume** and **Stop** are there, in the menu you get by right-clicking the menu bar timer on macOS, and in the small floating bar and tray icon on Windows. You can close the panel; recording carries on.
3. The recording is on your Desktop, named like `buddi audio 2026-11-30 at 14.05.09.m4a`.

There are no settings: your default microphone, saved as one-channel AAC in an M4A file at 96 kbit/s (about 43 MB an hour), which phones, computers and browsers play. Sound carries on while the screen is locked; it stops, and is saved, if the computer sleeps, you quit, or you switch to another account. A recording cut off by a crash is recovered the next time buddi starts. The microphone is open only while you record.

## Appearance

Choose **System**, **Light** or **Dark** in settings. The **Glass** slider sets how much shows through the whole panel, tinted white in light and black in dark; 0% is solid pure white or black. The tint never goes away completely, so text stays readable.

| System | What you see |
|---|---|
| macOS 26 and later | Apple's Liquid Glass |
| macOS 13 to 15 | A frosted blur |
| Windows 11, 22H2 and later | Windows' frosted material |
| Windows 10 and earlier Windows 11 | Solid |

It stays solid while **Reduce transparency** (macOS) is on, or while **Transparency effects** are off or high contrast is on (Windows).

## What the system monitor can show

Computers differ in what they report, and the panel says **Not available** rather than guess. macOS has no public interface for temperatures, so they appear only where the sensors can be read. Many Windows PCs report no temperature at all without extra drivers, which buddi does not install.

## Privacy

Everything stays on your computer; buddi makes no network connections and uses the microphone only while you record audio. Clipboard history skips copies that apps mark as private, password managers, and text that looks like a password or access key. That last check is a safety net and cannot catch everything. History is stored unencrypted in your user folder, readable only by your account.

| | macOS | Windows |
|---|---|---|
| Notes, history and settings | `~/Library/Application Support/buddi` and `defaults` domain `com.buddi.app` | `%APPDATA%\buddi` |
| Screen and audio recordings | Your Desktop (while recording: `Recordings in progress` in the folder above) | The same |

## Permissions and limits

| Feature | macOS | Windows |
|---|---|---|
| Audio Recording | Needs **Microphone** permission, and asks once to use the Desktop | **Microphone access**, for desktop apps too, must be on in Windows' privacy settings |
| Screen Recording | Needs **Screen & System Audio Recording** permission (then reopen buddi), and asks once to use the Desktop | Windows 10 version 1903 or later. Leaving the panel out of videos needs version 2004; Windows 10 may draw a yellow border around what is recorded |
| Paste straight from history | Needs **Accessibility** permission | Not into apps run as administrator |
| Clipboard history | macOS may ask to allow reading the clipboard | No permission needed |
| Cleaning Mode | Needs **Accessibility** permission. Cannot block the power / Touch ID button; some trackpad gestures may still work | Cannot block Ctrl+Alt+Del, Win+L, the power button or keys handled by the keyboard itself |
| Keep Awake | Closing the lid or choosing Sleep still sleeps | The same |

Releases are signed with the project's own certificate (not an Apple Developer ID), so macOS keeps the permissions you grant across updates. Updating from 1.1 or earlier, turn the entry off and on once in System Settings, or remove it and add it again.

## Together with blankr.

You can install both. They keep separate notes, history and settings, and use different shortcuts. If both are recording the clipboard, each keeps its own history; turn one off if you want only one.

## Build

You need [Rust](https://rustup.rs) 1.90 or later.

```bash
# macOS (needs Xcode's command line tools and actool)
scripts/build-macos.sh --universal --dmg      # dist/buddi-<version>-macOS-universal.dmg
```

```powershell
# Windows (needs the Visual Studio C++ build tools and NSIS)
pwsh scripts/build-windows.ps1                # dist\buddi-<version>-Windows-x64-Setup.exe
```

On a Mac, use `scripts/cargo.sh` wherever you would type `cargo`. It keeps every downloaded library, the shared blankr. code included, in `.cargo-home/` inside this folder, so the project builds from wherever it lives (an external drive included) and needs no copy of blankr. beside it. Only the Rust toolchain and Xcode's tools come from the computer. Run `scripts/cargo.sh fetch --locked` once to be able to build offline.

See [how the code is shared](docs/shared-code.md), [the brand](docs/brand.md) and [how to release](docs/releasing.md).

## License and credits

**buddi** by [Sabiq Sabry](https://sabiq.dev) / novusian. Open-source libraries it includes are listed in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
