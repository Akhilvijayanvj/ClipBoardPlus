import SwiftUI

struct ClipboardItemRow: View {
    @State private var itemState: ClipboardItem
    let index: Int
    
    init(item: ClipboardItem, index: Int) {
        self._itemState = State(initialValue: item)
        self.index = index
    }
    
    var body: some View {
        HStack {
            iconForType(itemState.type)
                .foregroundColor(.secondary)
                .frame(width: 20)
            
            if itemState.type == "image", let data = itemState.thumbnailData, let nsImage = NSImage(data: data) {
                Image(nsImage: nsImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 40, height: 40)
                    .cornerRadius(4)
            } else {
                Text(itemState.content?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "")
                    .lineLimit(2)
                    .font(.system(.body, design: .monospaced))
            }
            
            Spacer()
            
            if index < 9 {
                Text("⌘\(index + 1)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.trailing, 4)
            }
            
            if itemState.pinned {
                Image(systemName: "pin.fill")
                    .foregroundColor(.accentColor)
                    .font(.caption)
            }
            
            if let app = itemState.application {
                Text(app)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Text(itemState.date, style: .time)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            PasteManager.shared.pasteItem(itemState)
        }
        .contextMenu {
            Button(itemState.pinned ? "Unpin" : "Pin") { 
                itemState.pinned.toggle()
                StorageManager.shared.updateItem(itemState)
            }
            Button(itemState.favorite ? "Unfavorite" : "Favorite") { 
                itemState.favorite.toggle()
                StorageManager.shared.updateItem(itemState)
            }
            Divider()
            Button("Delete", role: .destructive) {
                StorageManager.shared.deleteItem(itemState)
            }
        }
        // Sync State if external changes occur
        .onChange(of: StorageManager.shared.items) { _, newItems in
            if let updated = newItems.first(where: { $0.id == itemState.id }) {
                if updated != itemState {
                    itemState = updated
                }
            }
        }
    }
    
    @ViewBuilder
    private func iconForType(_ type: String) -> some View {
        switch type {
        case "text": Image(systemName: "text.alignleft")
        case "url": Image(systemName: "link")
        case "image": Image(systemName: "photo")
        case "file": Image(systemName: "doc")
        default: Image(systemName: "doc")
        }
    }
}
