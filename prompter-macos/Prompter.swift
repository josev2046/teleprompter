import Cocoa
import SwiftUI
import Combine
import Carbon.HIToolbox
import UniformTypeIdentifiers

@MainActor
class PrompterState: ObservableObject {
    @Published var script: String = """
    Keep your eyes right near the camera lens.
    Press Option+L to unlock, then drag the body to move or edges to resize.
    Press Option+L again to lock it back into click-through mode.
    Option+Space: Play/Pause | Option+R: Restart | Option+0: Reset window | Option+E: Edit | Option+O: Open .txt
    """ {
        didSet { recomputeTextHeight(); savePreferences() }
    }
    @Published var isPlaying: Bool = true {
        didSet { configureTimer() }
    }
    @Published var loop: Bool = true {
        didSet { savePreferences() }
    }
    @Published var scrollSpeed: Double = 0.7 {
        didSet { savePreferences() }
    }
    @Published var fontSize: Double = 19 {
        didSet { recomputeTextHeight(); savePreferences() }
    }
    @Published var backdropOpacity: Double = 0.50 {
        didSet { savePreferences() }
    }
    @Published var isClickThrough: Bool = true {
        didSet { onClickThroughChanged?(isClickThrough) }
    }
    @Published var scrollOffset: CGFloat = 85
    @Published var refreshToken: Int = 0

    var windowHeight: CGFloat = 95
    var windowWidth: CGFloat = 460
    var textHeight: CGFloat = 120
    var heightProvider: (() -> CGFloat)?
    private var scrollTimer: Timer?

    var onClickThroughChanged: ((Bool) -> Void)?
    var onOpenEditor: (() -> Void)?
    var onLoadFile: (() -> Void)?
    var onResetWindow: (() -> Void)?

    var visibleHeight: CGFloat {
        let h = heightProvider?() ?? windowHeight
        return h > 10 ? h : windowHeight
    }

    init() {
        // Restore saved settings. (Property observers do not fire inside init,
        // so loading here cannot overwrite the stored values.)
        let d = UserDefaults.standard
        if let saved = d.string(forKey: "script"), !saved.isEmpty { script = saved }
        if d.object(forKey: "scrollSpeed") != nil { scrollSpeed = min(2.5, max(0.2, d.double(forKey: "scrollSpeed"))) }
        if d.object(forKey: "fontSize") != nil { fontSize = min(36, max(15, d.double(forKey: "fontSize"))) }
        if d.object(forKey: "backdropOpacity") != nil { backdropOpacity = min(0.85, max(0.15, d.double(forKey: "backdropOpacity"))) }
        if d.object(forKey: "loop") != nil { loop = d.bool(forKey: "loop") }
        recomputeTextHeight()
        scrollOffset = visibleHeight
        configureTimer()
    }

    func savePreferences() {
        let d = UserDefaults.standard
        d.set(script, forKey: "script")
        d.set(scrollSpeed, forKey: "scrollSpeed")
        d.set(fontSize, forKey: "fontSize")
        d.set(backdropOpacity, forKey: "backdropOpacity")
        d.set(loop, forKey: "loop")
    }

    func recomputeTextHeight() {
        let size = CGFloat(fontSize)
        let base = NSFont.systemFont(ofSize: size, weight: .semibold)
        let font = base.fontDescriptor.withDesign(.rounded)
            .flatMap { NSFont(descriptor: $0, size: size) } ?? base
        let width = max(40, windowWidth - 36)
        let rect = (script as NSString).boundingRect(
            with: NSSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font]
        )
        textHeight = ceil(rect.height) + 4
        if scrollOffset < -(textHeight + 24) || scrollOffset > visibleHeight + 400 {
            scrollOffset = visibleHeight
        }
    }

    func configureTimer() {
        scrollTimer?.invalidate()
        scrollTimer = nil
        guard isPlaying else { return }
        let timer = Timer(timeInterval: 0.025, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.tick()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        scrollTimer = timer
    }

    private func tick() {
        guard isPlaying else { return }
        scrollOffset -= CGFloat(scrollSpeed)
        if scrollOffset < -(textHeight + 24) {
            if loop {
                scrollOffset = visibleHeight
            } else {
                isPlaying = false
            }
        }
    }

    func restart() {
        recomputeTextHeight()
        scrollOffset = visibleHeight
        refreshToken += 1
        if isPlaying {
            configureTimer()
        } else {
            isPlaying = true
        }
    }

    func nudgeScroll(by delta: CGFloat) {
        scrollOffset += delta
    }

    func adjustSpeed(by delta: Double) {
        scrollSpeed = (min(2.5, max(0.2, scrollSpeed + delta)) * 10).rounded() / 10
    }
}

struct PrompterView: View {
    @ObservedObject var state: PrompterState

    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .top) {
                Text(state.script)
                    .font(.system(size: CGFloat(state.fontSize), weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 18)
                    .offset(y: state.scrollOffset)
                    .id(state.refreshToken)
            }
            .background(Color.black.opacity(state.isClickThrough ? state.backdropOpacity : max(state.backdropOpacity, 0.75)))
            .overlay(RoundedRectangle(cornerRadius: state.isClickThrough ? 12 : 4).stroke(
                state.isClickThrough ? Color.white.opacity(0.15) : Color.yellow.opacity(0.9),
                lineWidth: state.isClickThrough ? 1 : 2
            ))
            .cornerRadius(state.isClickThrough ? 12 : 4)
            .clipped()
    }
}

struct ControlMenuView: View {
    @ObservedObject var state: PrompterState

    var body: some View {
        // Fixed height: scrollable controls above, Quit pinned below so it is always visible.
        VStack(spacing: 0) {
            ScrollView(.vertical, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Button(action: { state.onOpenEditor?() }) {
                            Label("Edit Script...", systemImage: "square.and.pencil")
                        }
                        Button(action: { state.onLoadFile?() }) {
                            Label("Load .txt...", systemImage: "doc.text")
                        }
                    }

                    HStack {
                        Button(action: { state.isPlaying.toggle() }) {
                            Label(state.isPlaying ? "Pause" : "Play", systemImage: state.isPlaying ? "pause.fill" : "play.fill")
                        }
                        Button(action: { state.restart() }) {
                            Label("Restart", systemImage: "arrow.counterclockwise")
                        }
                    }

                    HStack {
                        Button(action: { state.nudgeScroll(by: 40) }) {
                            Label("Scroll Up", systemImage: "arrow.up")
                        }
                        Button(action: { state.nudgeScroll(by: -40) }) {
                            Label("Scroll Down", systemImage: "arrow.down")
                        }
                    }

                    Button(action: { state.onResetWindow?() }) {
                        Label("Reset Window Size/Position", systemImage: "arrow.up.left.and.down.right.magnifyingglass")
                    }

                    Toggle(isOn: $state.isClickThrough) {
                        Text(state.isClickThrough ? "Locked (Click-Through ON)" : "Unlocked (Drag / Resize Edges)")
                            .font(.system(size: 12, weight: .medium))
                    }

                    Toggle(isOn: $state.loop) {
                        Text("Loop when finished").font(.system(size: 12, weight: .medium))
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Scroll Speed: \(state.scrollSpeed, specifier: "%.1f")").font(.system(size: 12))
                        Slider(value: $state.scrollSpeed, in: 0.2...2.5, step: 0.1)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Font Size: \(Int(state.fontSize)) pt").font(.system(size: 12))
                        Slider(value: $state.fontSize, in: 15...36, step: 1)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Backdrop Opacity: \(Int(state.backdropOpacity * 100))%").font(.system(size: 12))
                        Slider(value: $state.backdropOpacity, in: 0.15...0.85, step: 0.05)
                    }

                    Text("Opt+Space: Play/Pause | Opt+R: Restart | Opt+L: Lock/Unlock\nOpt+0: Reset window | Opt+E: Edit | Opt+O: Open .txt\nOpt+Up/Down: Speed | Opt+Left/Right: Nudge")
                        .font(.system(size: 10)).foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
            }
            Divider()
            HStack {
                Text("Prompter v0.2.0").font(.system(size: 10)).foregroundColor(.secondary)
                Spacer()
                Button("Quit") { NSApplication.shared.terminate(nil) }
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
        }
        .frame(width: 295, height: 400)
    }
}

// Borderless window that can take focus and drags itself from anywhere
// except a thin edge strip (left free for resizing).
final class PrompterWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    private var dragStartMouse: NSPoint?
    private var dragStartOrigin: NSPoint?

    override func sendEvent(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown:
            let p = event.locationInWindow
            let s = frame.size
            let edge: CGFloat = 8
            let nearEdge = p.x < edge || p.y < edge || p.x > s.width - edge || p.y > s.height - edge
            if nearEdge {
                dragStartMouse = nil
            } else {
                dragStartMouse = NSEvent.mouseLocation
                dragStartOrigin = frame.origin
            }
        case .leftMouseDragged:
            if let m = dragStartMouse, let o = dragStartOrigin {
                let now = NSEvent.mouseLocation
                setFrameOrigin(NSPoint(x: o.x + now.x - m.x, y: o.y + now.y - m.y))
                return
            }
        case .leftMouseUp:
            dragStartMouse = nil
        default:
            break
        }
        super.sendEvent(event)
    }
}

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSTextViewDelegate {
    let prompterState = PrompterState()
    var overlayWindow: NSWindow!
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var editorWindow: NSWindow?
    var editorTextView: NSTextView?
    var hotKeyRefs: [EventHotKeyRef?] = []
    var hotKeyHandlerRef: EventHandlerRef?

    let defaultSize = NSSize(width: 460, height: 95)

    func defaultFrame() -> NSRect {
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        return NSRect(
            x: screen.midX - defaultSize.width / 2,
            y: screen.maxY - defaultSize.height - 12,
            width: defaultSize.width,
            height: defaultSize.height
        )
    }

    func resetWindow() {
        overlayWindow.setFrame(defaultFrame(), display: true)
        overlayWindow.orderFrontRegardless()
        prompterState.windowHeight = defaultSize.height
        prompterState.windowWidth = defaultSize.width
        prompterState.restart()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupEditMenu()

        let startFrame = defaultFrame()

        overlayWindow = PrompterWindow(
            contentRect: startFrame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        overlayWindow.isOpaque = false
        overlayWindow.backgroundColor = .clear
        overlayWindow.hasShadow = false
        overlayWindow.level = .statusBar
        overlayWindow.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        overlayWindow.ignoresMouseEvents = prompterState.isClickThrough
        overlayWindow.sharingType = .none
        overlayWindow.isMovableByWindowBackground = false // PrompterWindow handles dragging itself
        overlayWindow.minSize = NSSize(width: 220, height: 55)
        overlayWindow.delegate = self

        let host = NSHostingView(rootView: PrompterView(state: prompterState))
        host.sizingOptions = []
        overlayWindow.contentView = host
        overlayWindow.setFrame(startFrame, display: true)
        overlayWindow.orderFrontRegardless()

        prompterState.windowHeight = defaultSize.height
        prompterState.windowWidth = defaultSize.width
        prompterState.heightProvider = { [weak self] in
            self?.overlayWindow?.frame.height ?? 95
        }
        prompterState.recomputeTextHeight()
        prompterState.restart()

        prompterState.onClickThroughChanged = { [weak self] locked in
            guard let self else { return }
            let savedFrame = self.overlayWindow.frame
            self.overlayWindow.ignoresMouseEvents = locked
            if locked {
                self.overlayWindow.styleMask = [.borderless]
            } else {
                self.overlayWindow.styleMask = [.borderless, .resizable]
                self.overlayWindow.makeKeyAndOrderFront(nil)
            }
            self.overlayWindow.setFrame(savedFrame, display: true)
        }
        prompterState.onOpenEditor = { [weak self] in self?.openScriptEditor() }
        prompterState.onLoadFile = { [weak self] in self?.loadScriptFromFile() }
        prompterState.onResetWindow = { [weak self] in self?.resetWindow() }

        popover = NSPopover()
        popover.behavior = .transient
        let controller = NSHostingController(rootView: ControlMenuView(state: prompterState))
        popover.contentViewController = controller
        popover.contentSize = NSSize(width: 295, height: 400)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "captions.bubble", accessibilityDescription: "Prompter")
            button.action = #selector(togglePopover(_:))
            button.target = self
        }

        registerCarbonHotkeys()
    }

    func windowDidResize(_ notification: Notification) {
        if let win = notification.object as? NSWindow, win === overlayWindow {
            prompterState.windowHeight = win.frame.height
            prompterState.windowWidth = win.frame.width
            prompterState.recomputeTextHeight()
        }
    }

    private func setupEditMenu() {
        let mainMenu = NSMenu()
        let editMenuItem = NSMenuItem()
        let editMenu = NSMenu(title: "Edit")

        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")

        editMenuItem.submenu = editMenu
        mainMenu.addItem(editMenuItem)
        NSApp.mainMenu = mainMenu
    }

    func openScriptEditor() {
        popover.performClose(nil)
        if let win = editorWindow {
            editorTextView?.string = prompterState.script
            win.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 640, height: 460),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        win.title = "Prompter Script Editor"
        win.center()
        win.isReleasedWhenClosed = false

        let scrollView = NSScrollView(frame: win.contentView!.bounds)
        scrollView.autoresizingMask = [.width, .height]
        scrollView.hasVerticalScroller = true
        scrollView.borderType = .noBorder

        let textView = NSTextView(frame: scrollView.bounds)
        textView.minSize = NSSize(width: 0, height: scrollView.contentSize.height)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.font = NSFont.systemFont(ofSize: 15)
        textView.string = prompterState.script
        textView.isRichText = false
        textView.allowsUndo = true
        textView.delegate = self

        scrollView.documentView = textView
        win.contentView = scrollView

        editorWindow = win
        editorTextView = textView
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func loadScriptFromFile() {
        popover.performClose(nil)
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.plainText]
        NSApp.activate(ignoringOtherApps: true)
        if panel.runModal() == .OK, let url = panel.url,
           let content = try? String(contentsOf: url, encoding: .utf8) {
            let cleaned = content.replacingOccurrences(of: "\r\n", with: "\n")
            prompterState.script = cleaned
            editorTextView?.string = cleaned
            prompterState.restart()
        }
    }

    private func registerCarbonHotkeys() {
        let signature: OSType = 0x50524D54 // "PRMT"
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        let userData = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())

        InstallEventHandler(GetApplicationEventTarget(), { _, event, userData in
            guard let userData, let event else { return OSStatus(eventNotHandledErr) }
            var id = EventHotKeyID()
            let s = GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &id
            )
            guard s == noErr, id.signature == 0x50524D54 else { return OSStatus(eventNotHandledErr) }
            let keyID = id.id
            MainActor.assumeIsolated {
                let del = Unmanaged<AppDelegate>.fromOpaque(userData).takeUnretainedValue()
                switch keyID {
                case 1: del.prompterState.isPlaying.toggle()
                case 2: del.prompterState.isClickThrough.toggle()
                case 3: del.prompterState.adjustSpeed(by: 0.1)
                case 4: del.prompterState.adjustSpeed(by: -0.1)
                case 5: del.prompterState.nudgeScroll(by: 40)
                case 6: del.prompterState.nudgeScroll(by: -40)
                case 7: del.prompterState.restart()
                case 8: del.resetWindow()
                case 9: del.openScriptEditor()
                case 10: del.loadScriptFromFile()
                default: break
                }
            }
            return noErr
        }, 1, &eventType, userData, &hotKeyHandlerRef)

        let bindings: [(UInt32, UInt32, UInt32)] = [
            (UInt32(kVK_Space), UInt32(optionKey), 1),
            (UInt32(kVK_ANSI_L), UInt32(optionKey), 2),
            (UInt32(kVK_UpArrow), UInt32(optionKey), 3),
            (UInt32(kVK_DownArrow), UInt32(optionKey), 4),
            (UInt32(kVK_LeftArrow), UInt32(optionKey), 5),
            (UInt32(kVK_RightArrow), UInt32(optionKey), 6),
            (UInt32(kVK_ANSI_R), UInt32(optionKey), 7),
            (UInt32(kVK_ANSI_0), UInt32(optionKey), 8),
            (UInt32(kVK_ANSI_E), UInt32(optionKey), 9),
            (UInt32(kVK_ANSI_O), UInt32(optionKey), 10),
        ]

        for (keyCode, modifiers, hkID) in bindings {
            var ref: EventHotKeyRef?
            let hk = EventHotKeyID(signature: signature, id: hkID)
            let status = RegisterEventHotKey(keyCode, modifiers, hk, GetApplicationEventTarget(), 0, &ref)
            if status == noErr {
                hotKeyRefs.append(ref)
            }
        }
    }

    @objc func togglePopover(_ sender: AnyObject?) {
        guard let button = statusItem.button else { return }
        if popover.isShown { popover.performClose(sender) }
        else { popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY); NSApp.activate(ignoringOtherApps: true) }
    }
}

extension AppDelegate {
    func textDidChange(_ notification: Notification) {
        if let tv = notification.object as? NSTextView {
            prompterState.script = tv.string
        }
    }
}

// Keep a strong reference: NSApplication.delegate is weak.
let app = NSApplication.shared
let appDelegate = MainActor.assumeIsolated { AppDelegate() }
app.delegate = appDelegate
app.run()
