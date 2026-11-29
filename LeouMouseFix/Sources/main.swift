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
        buildMenu()
        startTap()
    }

    private func buildMenu() {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Finder Back/Forward Remapping", action: nil, keyEquivalent: ""))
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
            NSLog("MouseFix: event tap unavailable. Grant Accessibility permission, then relaunch.")
            return
        }
        tap = created
        source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, created, 0)
        if let source { CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes) }
        CGEvent.tapEnable(tap: created, enable: true)
    }

    private func handle(event: CGEvent, type: CGEventType) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        }
        guard enabled,
              NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.finder",
              type == .otherMouseDown || type == .otherMouseUp else { return Unmanaged.passUnretained(event) }
        let button = event.getIntegerValueField(.mouseEventButtonNumber)
        guard button == 3 || button == 4 else { return Unmanaged.passUnretained(event) }
        if type == .otherMouseDown {
            let keyCode: CGKeyCode = button == 3 ? 33 : 30 // [ and ]
            let down = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: true)
            down?.flags = .maskCommand
            down?.post(tap: .cgSessionEventTap)
            let up = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: false)
            up?.flags = .maskCommand
            up?.post(tap: .cgSessionEventTap)
        }
        return nil // Consume the mouse event in Finder so it cannot trigger a second action.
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
