import Foundation
import AppKit

class PasteManager {
    static let shared = PasteManager()
    
    private init() {}
    
    func pasteItem(_ item: ClipboardItem) {
        DispatchQueue.main.async {
            WindowManager.shared.hide()
            
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            
            if let content = item.content {
                if item.type == "file" {
                    pasteboard.writeObjects([NSURL(fileURLWithPath: content)])
                } else if item.type == "url" {
                    pasteboard.setString(content, forType: .string)
                } else {
                    pasteboard.setString(content, forType: .string)
                }
            } else if item.type == "image", let data = item.thumbnailData {
                pasteboard.setData(data, forType: .png)
            }
            
            self.simulatePaste()
        }
    }
    
    private func simulatePaste() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let accessEnabled = AXIsProcessTrustedWithOptions(options as CFDictionary)
        
        if !accessEnabled {
            print("Accessibility not enabled")
            return
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let vKeyCode: CGKeyCode = 0x09 // 'v'
            
            let eventDown = CGEvent(keyboardEventSource: nil, virtualKey: vKeyCode, keyDown: true)
            eventDown?.flags = .maskCommand
            eventDown?.post(tap: .cghidEventTap)
            
            let eventUp = CGEvent(keyboardEventSource: nil, virtualKey: vKeyCode, keyDown: false)
            eventUp?.flags = .maskCommand
            eventUp?.post(tap: .cghidEventTap)
        }
    }
}
