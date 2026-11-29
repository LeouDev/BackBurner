# Leou Mouse Fix

A small, free menu bar utility for macOS. It maps mouse side buttons to Finder's Back and Forward keyboard shortcuts while Finder is the frontmost app.

## Behavior

- Mouse button 3 (Back) sends `Command + [` in Finder.
- Mouse button 4 (Forward) sends `Command + ]` in Finder.
- Other apps are left alone, so browser Back and Forward retain their regular behavior.
- Use the menu bar's ↔ icon to pause/resume remapping or quit.

The app uses macOS's global mouse event stream and does not identify a physical mouse. It applies to any mouse that reports those standard side-button numbers; the Rapoo MT760L was detected on this Mac as “Rapoo BT Mouse,” but macOS does not include a device ID in the event stream used here. If your buttons are numbered differently by the mouse/driver, this mapping may need adjustment.

## Build and run

Requires macOS and Apple's Swift compiler (included with Xcode Command Line Tools).

```sh
cd LeouMouseFix
./build.sh
open "Leou Mouse Fix.app"
```

The build script compiles a native Apple Silicon/Intel-compatible macOS app on the Mac where it runs and locally ad-hoc signs the bundle. It does not download software, change Gatekeeper settings, or require a paid developer account. The app is not notarized; build it locally from this source rather than downloading a prebuilt copy from an unknown source.

## Accessibility permission

The app needs Accessibility access to intercept mouse clicks and post the keyboard shortcut.

1. Launch the app once from Finder (open `Leou Mouse Fix.app`).
2. Open **System Settings → Privacy & Security → Accessibility**.
3. Enable **Leou Mouse Fix**. If it is not listed, use **+** and choose the app bundle you just built.
4. Quit and reopen the app. Its ↔ menu bar icon should appear.
5. In Finder, test Back and Forward. In Safari/Chrome, confirm the buttons retain their usual behavior.

To remove access, turn it off in Accessibility settings and quit or delete the app. No login item or background launch is installed by this project.

## Troubleshooting

- If there is no ↔ icon or remapping does not work, confirm Accessibility access and relaunch.
- If the buttons are reversed or do nothing, the mouse/driver reports different button numbers. The app deliberately only handles standard side-button values 3 and 4; edit the mapping in `Sources/main.swift` if needed.
- To pause remapping without quitting, choose **Pause Remapping** from the ↔ menu.
