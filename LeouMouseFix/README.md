# Leou Mouse Fix

A small, free menu bar utility for macOS. It maps mouse side buttons to Finder's Back and Forward keyboard shortcuts while Finder is the frontmost app.

## Behavior

- Mouse button 3 triggers Finder's **Go → Back** (`Command + [`).
- Mouse button 4 triggers Finder's **Go → Forward** (`Command + ]`).
- It presses Finder's own menu items, so it works with any keyboard layout or system language. If those menu items can't be found, it falls back to sending the US-layout shortcut.
- Other apps are left alone, so browser Back and Forward retain their regular behavior.
- Use the menu bar's ↔ icon to pause/resume remapping or quit.

The app uses macOS's global mouse event stream and does not identify a physical mouse. It applies to any mouse that reports those standard side-button numbers; the Rapoo MT760L was detected on this Mac as “Rapoo BT Mouse,” but macOS does not include a device ID in the event stream used here. If your buttons are numbered differently by the mouse/driver, this mapping may need adjustment.

## Build and run

Requires macOS and the full **Xcode** app (free from the App Store). The Command Line Tools alone are not enough, because `build.sh` uses `xcodebuild`. If Xcode is installed but the build fails with a "requires Xcode" error, run `sudo xcode-select -s /Applications/Xcode.app`.

```sh
cd LeouMouseFix
./build.sh
open "Leou Mouse Fix.app"
```

The build script compiles a native app for the Mac architecture where the build runs and locally ad-hoc signs the bundle. It does not download software, change Gatekeeper settings, or require a paid developer account. The app is not notarized; build it locally from this source rather than downloading a prebuilt copy from an unknown source.

## Accessibility permission

The app needs Accessibility access to intercept mouse clicks and post the keyboard shortcut.

1. Launch the app from Finder (open `Leou Mouse Fix.app`). macOS asks for Accessibility access and adds the app to the list.
2. Click **Open System Settings** in that prompt, or go to **System Settings → Privacy & Security → Accessibility**.
3. Turn on **Leou Mouse Fix**. If it is not listed, use **+** and choose the app bundle you just built.
4. Within a couple of seconds the ↔ menu changes from "Waiting for Accessibility permission" to "✓ Active". No relaunch is needed.
5. In Finder, test Back and Forward. In Safari/Chrome, confirm the buttons retain their usual behavior.

To remove access, turn it off in Accessibility settings and quit or delete the app. No login item or background launch is installed by this project.

## Troubleshooting

- If the ↔ menu keeps saying "Waiting for Accessibility permission" while the switch is on, the entry belongs to an older build. This happens after every rebuild: each local build gets a new ad-hoc signature, so macOS treats it as a different app. Remove it with **−** (or run `tccutil reset Accessibility com.leou.mousefix`), relaunch the app, and turn on the new entry.
- If the buttons are reversed or do nothing, the mouse/driver reports different button numbers. The app deliberately only handles standard side-button values 3 and 4; edit the mapping in `Sources/main.swift` if needed.
- To pause remapping without quitting, choose **Pause Remapping** from the ↔ menu.
