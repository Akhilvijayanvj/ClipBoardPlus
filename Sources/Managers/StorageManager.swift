import Foundation
import SQLite
import SwiftUI

@MainActor
class StorageManager: ObservableObject {
    static let shared = StorageManager()
    
    @Published var items: [ClipboardItem] = []
    
    private var db: Connection!
    
    private let table = Table("clipboard_items")
    private let idCol = Expression<String>("id")
    private let contentCol = Expression<String?>("content")
    private let typeCol = Expression<String>("type")
    private let dateCol = Expression<Date>("date")
    private let applicationCol = Expression<String?>("application")
    private let favoriteCol = Expression<Bool>("favorite")
    private let pinnedCol = Expression<Bool>("pinned")
    private let contentHashCol = Expression<String>("contentHash")
    private let thumbnailDataCol = Expression<Data?>("thumbnailData")
    
    private init() {
        setupDatabase()
        fetchItems()
    }
    
    private func setupDatabase() {
        let fileManager = FileManager.default
        guard let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
        let appDir = appSupport.appendingPathComponent("ClipBoardPlus")
        try? fileManager.createDirectory(at: appDir, withIntermediateDirectories: true)
        
        let dbPath = appDir.appendingPathComponent("db.sqlite3").path
        do {
            db = try Connection(dbPath)
            try db.run(table.create(ifNotExists: true) { t in
                t.column(idCol, primaryKey: true)
                t.column(contentCol)
                t.column(typeCol)
                t.column(dateCol)
                t.column(applicationCol)
                t.column(favoriteCol)
                t.column(pinnedCol)
                t.column(contentHashCol)
                t.column(thumbnailDataCol)
            })
        } catch {
            print("Database setup failed: \(error)")
        }
    }
    
    func fetchItems() {
        guard let db = db else { return }
        do {
            let query = table.order(dateCol.desc)
            var fetched: [ClipboardItem] = []
            for row in try db.prepare(query) {
                let item = ClipboardItem(
                    id: UUID(uuidString: row[idCol]) ?? UUID(),
                    content: row[contentCol],
                    type: row[typeCol],
                    date: row[dateCol],
                    application: row[applicationCol],
                    favorite: row[favoriteCol],
                    pinned: row[pinnedCol],
                    contentHash: row[contentHashCol],
                    thumbnailData: row[thumbnailDataCol]
                )
                fetched.append(item)
            }
            self.items = fetched
        } catch {
            print("Fetch failed: \(error)")
        }
    }
    
    func saveItem(_ item: ClipboardItem) {
        guard let db = db else { return }
        do {
            let insert = table.insert(
                idCol <- item.id.uuidString,
                contentCol <- item.content,
                typeCol <- item.type,
                dateCol <- item.date,
                applicationCol <- item.application,
                favoriteCol <- item.favorite,
                pinnedCol <- item.pinned,
                contentHashCol <- item.contentHash,
                thumbnailDataCol <- item.thumbnailData
            )
            try db.run(insert)
            fetchItems()
            enforceLimit()
        } catch {
            print("Save failed: \(error)")
        }
    }
    
    func updateItem(_ item: ClipboardItem) {
        guard let db = db else { return }
        do {
            let record = table.filter(idCol == item.id.uuidString)
            let update = record.update(
                favoriteCol <- item.favorite,
                pinnedCol <- item.pinned
            )
            try db.run(update)
            fetchItems()
        } catch {
            print("Update failed: \(error)")
        }
    }
    
    func deleteItem(_ item: ClipboardItem) {
        guard let db = db else { return }
        do {
            let record = table.filter(idCol == item.id.uuidString)
            try db.run(record.delete())
            fetchItems()
        } catch {
            print("Delete failed: \(error)")
        }
    }
    
    private func enforceLimit() {
        let maxLimit = SettingsManager.shared.maxHistory
        if items.count > maxLimit {
            let countToDelete = items.count - maxLimit
            let unpinnedItems = items.filter { !$0.pinned }.sorted { $0.date < $1.date }
            let itemsToDelete = unpinnedItems.prefix(countToDelete)
            
            for item in itemsToDelete {
                deleteItem(item)
            }
        }
    }
    
    func clearHistory(keepPinned: Bool = true) {
        guard let db = db else { return }
        do {
            if keepPinned {
                let record = table.filter(pinnedCol == false)
                try db.run(record.delete())
            } else {
                try db.run(table.delete())
            }
            fetchItems()
        } catch {
            print("Clear failed: \(error)")
        }
    }
}
