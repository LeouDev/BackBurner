import AppKit
import ApplicationServices
import CoreGraphics

final class MouseFix: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var enabled = true

    override init() {
        super.init()
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.title = "↔"
        // Shows the system prompt and adds the app to the Accessibility list, so the user doesn't have to find it with +.
        AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary)
        startTap()
        buildMenu()
    }

    private func buildMenu() {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Finder Back/Forward Remapping", action: nil, keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: tap == nil ? "⚠️ Waiting for Accessibility permission" : "✓ Active", action: nil, keyEquivalent: ""))
        menu.addItem(.separator())
        let toggle = NSMenuItem(title: enabled ? "Pause Remapping" : "Resume Remapping", action: #selector(toggleEnabled), keyEquivalent: "")
        toggle.target = self
        menu.addItem(toggle)
        let permission = NSMenuItem(title: "Accessibility Permission…", action: #selector(openPrivacy), keyEquivalent: "")
        permission.target = self
        menu.addItem(permission)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        statusItem.menu = menu
    }

    private func startTap() {
        let mask = (CGEventMask(1) << CGEventType.otherMouseDown.rawValue) | (CGEventMask(1) << CGEventType.otherMouseUp.rawValue)
        guard let created = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap, eventsOfInterest: mask, callback: { _, type, event, refcon in
            guard let refcon else { return Unmanaged.passUnretained(event) }
            let app = Unmanaged<MouseFix>.fromOpaque(refcon).takeUnretainedValue()
            return app.handle(event: event, type: type)
        }, userInfo: Unmanaged.passUnretained(self).toOpaque()) else {
            // Keep retrying, so granting permission takes effect without a relaunch.
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.startTap() }
            return
        }
        tap = created
        source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, created, 0)
        if let source { CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes) }
        CGEvent.tapEnable(tap: created, enable: true)
        buildMenu()
    }

    private func handle(event: CGEvent, type: CGEventType) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        }
        guard enabled,
              let finder = NSWorkspace.shared.frontmostApplication,
              finder.bundleIdentifier == "com.apple.finder",
              type == .otherMouseDown || type == .otherMouseUp else { return Unmanaged.passUnretained(event) }
        let button = event.getIntegerValueField(.mouseEventButtonNumber)
        guard button == 3 || button == 4 else { return Unmanaged.passUnretained(event) }
        if type == .otherMouseDown {
            let back = button == 3
            let pid = finder.processIdentifier
            // Off the main thread: a slow Accessibility call must not stall the event tap.
            axQueue.async {
                if !MouseFix.pressFinderMenuItem(pid: pid, cmdChar: back ? "[" : "]") {
                    MouseFix.postShortcut(keyCode: back ? 33 : 30) // US-layout [ and ]
                }
            }
        }
        return nil // Consume the mouse event in Finder so it cannot trigger a second action.
    }

    private let axQueue = DispatchQueue(label: "MouseFix.accessibility")

    // Finds Finder's Back/Forward menu item by its Cmd+[ / Cmd+] shortcut, so it works with any keyboard layout or UI language.
    private static func pressFinderMenuItem(pid: pid_t, cmdChar: String) -> Bool {
        func value(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
            var result: CFTypeRef?
            return AXUIElementCopyAttributeValue(element, name as CFString, &result) == .success ? result : nil
        }
        func children(_ element: AXUIElement) -> [AXUIElement] {
            value(element, kAXChildrenAttribute) as? [AXUIElement] ?? []
        }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 1)
        guard let bar = value(app, kAXMenuBarAttribute) else { return false }
        for barItem in children(bar as! AXUIElement) {
            for menu in children(barItem) {
                for item in children(menu) where value(item, kAXMenuItemCmdCharAttribute) as? String == cmdChar
                    && (value(item, kAXMenuItemCmdModifiersAttribute) as? Int) == 0 { // 0 means Command only
                    AXUIElementPerformAction(item, kAXPressAction as CFString)
                    return true
                }
            }
        }
        return false
    }

    private static func postShortcut(keyCode: CGKeyCode) {
        for keyDown in [true, false] {
            let key = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: keyDown)
            key?.flags = .maskCommand
            key?.post(tap: .cgSessionEventTap)
        }
    }

    @objc private func toggleEnabled() { enabled.toggle(); buildMenu() }
    @objc private func openPrivacy() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity?Privacy_Accessibility")!)
    }
    @objc private func quit() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = MouseFix()
app.delegate = delegate
app.run()
