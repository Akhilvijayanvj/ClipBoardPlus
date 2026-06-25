import SwiftUI
import AppKit
import ServiceManagement

@main
struct ClipBoardPlusApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        MenuBarExtra("ClipBoard+", systemImage: "clipboard") {
            Button("Open History") {
                WindowManager.shared.show()
            }
            .keyboardShortcut("v", modifiers: [.control])
            
            Divider()
            
            Button("Preferences...") {
                openPreferences()
            }
            
            Divider()
            
            Button("Quit ClipBoard+") {
                NSApplication.shared.terminate(nil)
            }
        }
        
        Settings {
            PreferencesView()
        }
    }
    
    private func openPreferences() {
        if #available(macOS 14.0, *) {
            NSApp.activate(ignoringOtherApps: true)
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        } else {
            NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        _ = AXIsProcessTrustedWithOptions(options as CFDictionary)
        
        Task { @MainActor in
            WindowManager.shared.setup()
            HotkeyManager.shared.setup()
            ClipboardMonitor.shared.start()
            
            setupLaunchAtLogin()
        }
    }
    
    private func setupLaunchAtLogin() {
        let service = SMAppService.mainApp
        if SettingsManager.shared.launchAtLogin {
            try? service.register()
        } else {
            try? service.unregister()
        }
    }
}
