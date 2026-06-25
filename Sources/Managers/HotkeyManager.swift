import Foundation
import KeyboardShortcuts

@MainActor
class HotkeyManager {
    static let shared = HotkeyManager()
    
    private init() {}
    
    func setup() {
        KeyboardShortcuts.onKeyDown(for: .togglePopup) {
            WindowManager.shared.toggle()
        }
    }
}
