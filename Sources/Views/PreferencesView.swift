import SwiftUI
import KeyboardShortcuts
import ServiceManagement
import SwiftData

struct PreferencesView: View {
    @ObservedObject var settings = SettingsManager.shared
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        Form {
            Section(header: Text("General")) {
                Toggle("Launch at Login", isOn: Binding(
                    get: { settings.launchAtLogin },
                    set: { newValue in
                        settings.launchAtLogin = newValue
                        let service = SMAppService.mainApp
                        if newValue {
                            try? service.register()
                        } else {
                            try? service.unregister()
                        }
                    }
                ))
                
                Picker("Theme", selection: $settings.theme) {
                    Text("System").tag("system")
                    Text("Light").tag("light")
                    Text("Dark").tag("dark")
                }
                
                KeyboardShortcuts.Recorder("Global Shortcut:", name: .togglePopup)
            }
            
            Section(header: Text("History")) {
                Stepper("Maximum Items: \(settings.maxHistory)", value: $settings.maxHistory, in: 100...10000, step: 100)
                
                Toggle("Ignore Passwords (1Password, Bitwarden, etc.)", isOn: $settings.ignorePasswords)
                
                Button("Clear All History (Keep Pinned)") {
                    StorageManager.shared.clearHistory(keepPinned: true)
                }
                
                Button("Clear Everything") {
                    StorageManager.shared.clearHistory(keepPinned: false)
                }
                .foregroundColor(.red)
            }
        }
        .padding(20)
        .frame(width: 450, height: 350)
    }
}
