import Foundation
import SwiftUI
import KeyboardShortcuts

class SettingsManager: ObservableObject {
    static let shared = SettingsManager()
    
    @AppStorage("maxHistory") var maxHistory: Int = 5000
    @AppStorage("launchAtLogin") var launchAtLogin: Bool = false
    @AppStorage("theme") var theme: String = "system" // system, light, dark
    @AppStorage("popupSizeWidth") var popupSizeWidth: Double = 400
    @AppStorage("popupSizeHeight") var popupSizeHeight: Double = 500
    @AppStorage("popupPosition") var popupPosition: String = "cursor" // cursor, center
    @AppStorage("maxImageSizeMB") var maxImageSizeMB: Int = 10
    @AppStorage("ignorePasswords") var ignorePasswords: Bool = true
    @AppStorage("ignoredApps") var ignoredApps: String = "" // comma separated
    @AppStorage("syncEnabled") var syncEnabled: Bool = false
    
    private init() {}
}
