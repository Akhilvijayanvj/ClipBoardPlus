import Foundation
import AppKit
import CryptoKit

@MainActor
class ClipboardMonitor: ObservableObject {
    static let shared = ClipboardMonitor()
    
    private let pasteboard = NSPasteboard.general
    private var lastChangeCount: Int = 0
    private var timer: Timer?
    
    private init() {
        lastChangeCount = pasteboard.changeCount
    }
    
    func start() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.checkForChanges()
            }
        }
    }
    
    func stop() {
        timer?.invalidate()
        timer = nil
    }
    
    private func checkForChanges() {
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount
        
        processPasteboard()
    }
    
    private func processPasteboard() {
        if let types = pasteboard.types, types.contains(NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType")) {
            return
        }
        if SettingsManager.shared.ignorePasswords, isPasswordManagerApp() {
            return
        }
        
        // URLs and Files
        if let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], let first = urls.first {
            let content = first.absoluteString
            if first.isFileURL {
                save(content: first.path, type: "file", hash: hash(first.path))
            } else {
                save(content: content, type: "url", hash: hash(content))
            }
            return
        }
        
        // Text
        if let text = pasteboard.string(forType: .string) {
            save(content: text, type: "text", hash: hash(text))
            return
        }
        
        // Images
        if let images = pasteboard.readObjects(forClasses: [NSImage.self], options: nil) as? [NSImage], let first = images.first {
            if let tiff = first.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff), let data = bitmap.representation(using: .png, properties: [:]) {
                save(content: nil, type: "image", hash: hash(data), thumbnailData: data)
            }
            return
        }
    }
    
    private func isPasswordManagerApp() -> Bool {
        if let activeApp = NSWorkspace.shared.frontmostApplication {
            let name = activeApp.localizedName?.lowercased() ?? ""
            let ignored = ["1password", "bitwarden", "lastpass", "enpass", "keepassxc", "keychain"]
            if ignored.contains(where: name.contains) {
                return true
            }
        }
        return false
    }
    
    private func save(content: String?, type: String, hash: String, thumbnailData: Data? = nil) {
        if let last = StorageManager.shared.items.first {
            if last.contentHash == hash {
                return
            }
        }
        
        let appName = NSWorkspace.shared.frontmostApplication?.localizedName
        
        let item = ClipboardItem(
            content: content,
            type: type,
            application: appName,
            contentHash: hash,
            thumbnailData: thumbnailData
        )
        StorageManager.shared.saveItem(item)
    }
    
    private func hash(_ string: String) -> String {
        let data = Data(string.utf8)
        return hash(data)
    }
    
    private func hash(_ data: Data) -> String {
        let digest = SHA256.hash(data: data)
        return digest.compactMap { String(format: "%02x", $0) }.joined()
    }
}
