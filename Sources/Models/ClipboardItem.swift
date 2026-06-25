import Foundation

struct ClipboardItem: Identifiable, Equatable {
    var id: UUID
    var content: String?
    var type: String // "text", "url", "image", "file"
    var date: Date
    var application: String?
    var favorite: Bool
    var pinned: Bool
    var contentHash: String
    var thumbnailData: Data?

    init(id: UUID = UUID(), content: String? = nil, type: String, date: Date = Date(), application: String? = nil, favorite: Bool = false, pinned: Bool = false, contentHash: String, thumbnailData: Data? = nil) {
        self.id = id
        self.content = content
        self.type = type
        self.date = date
        self.application = application
        self.favorite = favorite
        self.pinned = pinned
        self.contentHash = contentHash
        self.thumbnailData = thumbnailData
    }
}
