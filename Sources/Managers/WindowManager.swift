import AppKit
import SwiftUI

@MainActor
class WindowManager: NSObject, NSWindowDelegate {
    static let shared = WindowManager()
    
    var panel: NSPanel?
    
    private override init() {
        super.init()
    }
    
    func setup() {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: SettingsManager.shared.popupSizeWidth, height: SettingsManager.shared.popupSizeHeight),
            styleMask: [.nonactivatingPanel, .borderless, .fullSizeContentView, .hudWindow],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.delegate = self
        
        let visualEffect = NSVisualEffectView()
        visualEffect.material = .popover
        visualEffect.blendingMode = .behindWindow
        visualEffect.state = .active
        
        // Add corner radius to the window
        visualEffect.wantsLayer = true
        visualEffect.layer?.cornerRadius = 12
        visualEffect.layer?.masksToBounds = true
        panel.isOpaque = false
        
        let hostingView = NSHostingView(rootView: HistoryView())
        
        visualEffect.addSubview(hostingView)
        hostingView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingView.topAnchor.constraint(equalTo: visualEffect.topAnchor),
            hostingView.bottomAnchor.constraint(equalTo: visualEffect.bottomAnchor),
            hostingView.leadingAnchor.constraint(equalTo: visualEffect.leadingAnchor),
            hostingView.trailingAnchor.constraint(equalTo: visualEffect.trailingAnchor)
        ])
        
        panel.contentView = visualEffect
        self.panel = panel
    }
    
    func toggle() {
        guard let panel = panel else { return }
        if panel.isVisible {
            hide()
        } else {
            show()
        }
    }
    
    func show() {
        guard let panel = panel else { return }
        positionPanel(panel)
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func hide() {
        panel?.orderOut(nil)
    }
    
    private func positionPanel(_ panel: NSPanel) {
        if SettingsManager.shared.popupPosition == "center" {
            panel.center()
        } else {
            let mouseLoc = NSEvent.mouseLocation
            var rect = panel.frame
            rect.origin = NSPoint(x: mouseLoc.x - rect.width / 2, y: mouseLoc.y - rect.height - 20)
            
            if let screen = NSScreen.screens.first(where: { NSMouseInRect(mouseLoc, $0.frame, false) }) {
                let screenRect = screen.visibleFrame
                if rect.minX < screenRect.minX { rect.origin.x = screenRect.minX + 10 }
                if rect.maxX > screenRect.maxX { rect.origin.x = screenRect.maxX - rect.width - 10 }
                if rect.minY < screenRect.minY { rect.origin.y = screenRect.minY + 10 }
                if rect.maxY > screenRect.maxY { rect.origin.y = screenRect.maxY - rect.height - 10 }
            }
            panel.setFrame(rect, display: true)
        }
    }
    
    func windowDidResignKey(_ notification: Notification) {
        hide()
    }
}
