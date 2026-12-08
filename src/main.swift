import AppKit
import Carbon

final class TableCapture: NSObject, NSApplicationDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private var hotKey: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?
    private var busy = false
    private var lastResult = "框选截图，识别结果直接复制"

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.title = "▦"
        statusItem.button?.toolTip = "截图转表格"
        statusItem.menu = NSMenu()
        statusItem.menu?.delegate = self
        var event = EventTypeSpec(eventClass: OSType(kEventClassKeyboard),
                                  eventKind: UInt32(kEventHotKeyPressed))
        let context = Unmanaged.passUnretained(self).toOpaque()
        let installed = InstallEventHandler(GetApplicationEventTarget(), { _, _, context in
            guard let context else { return OSStatus(eventNotHandledErr) }
            let app = Unmanaged<TableCapture>.fromOpaque(context).takeUnretainedValue()
            DispatchQueue.main.async { app.capture() }
            return noErr
        }, 1, &event, context, &eventHandler)

        if installed == noErr {
            let identifier = EventHotKeyID(signature: 0x54424C53, id: 1)
            let registered = RegisterEventHotKey(UInt32(kVK_ANSI_G),
                UInt32(cmdKey | optionKey | shiftKey), identifier,
                GetApplicationEventTarget(), 0, &hotKey)
            if registered != noErr { lastResult = "快捷键已被占用，可从菜单框选" }
        }
    }

    @objc private func capture() {
        guard !busy else { return }
        guard CGPreflightScreenCaptureAccess() || CGRequestScreenCaptureAccess() else {
            lastResult = "请在系统设置允许屏幕录制后，重新打开本工具"
            statusItem.button?.title = "▦!"
            return
        }

        busy = true
        lastResult = "正在框选或识别"
        statusItem.button?.title = "▦…"
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let result = try self.captureTable()
                DispatchQueue.main.async { self.finish(result: result) }
            } catch {
                DispatchQueue.main.async { self.finish(result: nil, error: error) }
            }
        }
    }

    private func captureTable() throws -> String? {
        let files = FileManager.default
        let folder = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try files.createDirectory(at: folder, withIntermediateDirectories: false,
                                  attributes: [.posixPermissions: 0o700])
        defer { try? files.removeItem(at: folder) }
        let image = folder.appendingPathComponent("capture.png")

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        process.arguments = ["-i", "-s", "-x", "-t", "png", image.path]
        try process.run()
        process.waitUntilExit()
        guard files.fileExists(atPath: image.path) else { return nil }
        return try recognizeTable(at: image)
    }

    private func finish(result: String?, error: Error? = nil) {
        busy = false
        if let result {
            let clipboard = NSPasteboard.general
            clipboard.clearContents()
            if clipboard.setString(result, forType: .string) {
                lastResult = "已复制 \(result.split(separator: "\n").count) 行，按 ⌘V 粘贴"
                statusItem.button?.title = "▦✓"
            } else {
                lastResult = "无法写入剪贴板，请重试"
                statusItem.button?.title = "▦!"
            }
        } else if let error {
            lastResult = error.localizedDescription
            statusItem.button?.title = "▦!"
        } else {
            lastResult = "已取消框选"
            statusItem.button?.title = "▦"
        }
    }

    @objc private func openRecordingSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func quit() { NSApp.terminate(nil) }
}

extension TableCapture: NSMenuDelegate {
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let captureItem = NSMenuItem(title: "框选并复制表格    ⇧⌥⌘G",
                                     action: #selector(capture), keyEquivalent: "")
        captureItem.target = self
        menu.addItem(captureItem)
        let status = NSMenuItem(title: lastResult, action: nil, keyEquivalent: "")
        menu.addItem(status)
        menu.addItem(.separator())
        let recording = NSMenuItem(title: "打开屏幕录制设置",
                                   action: #selector(openRecordingSettings), keyEquivalent: "")
        recording.target = self
        menu.addItem(recording)
        let quitItem = NSMenuItem(title: "退出截图转表格", action: #selector(quit), keyEquivalent: "")
        quitItem.target = self
        menu.addItem(quitItem)
    }
}

if CommandLine.arguments.count == 3, CommandLine.arguments[1] == "--recognize" {
    do {
        print(try recognizeTable(at: URL(fileURLWithPath: CommandLine.arguments[2])))
    } catch {
        FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8))
        exit(1)
    }
} else {
    let app = NSApplication.shared
    let delegate = TableCapture()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    app.run()
}
