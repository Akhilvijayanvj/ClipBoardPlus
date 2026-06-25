import SwiftUI

struct HistoryView: View {
    @ObservedObject private var storage = StorageManager.shared
    
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    let categories = ["All", "Text", "Images", "URLs", "Files", "Code", "Favorites", "Pinned"]
    
    @State private var selection: UUID?
    
    var filteredItems: [ClipboardItem] {
        var filtered = storage.items
        
        switch selectedCategory {
        case "Text": filtered = filtered.filter { $0.type == "text" }
        case "Images": filtered = filtered.filter { $0.type == "image" }
        case "URLs": filtered = filtered.filter { $0.type == "url" }
        case "Files": filtered = filtered.filter { $0.type == "file" }
        case "Favorites": filtered = filtered.filter { $0.favorite }
        case "Pinned": filtered = filtered.filter { $0.pinned }
        case "Code": filtered = filtered.filter { $0.type == "text" && isCode($0.content ?? "") }
        default: break
        }
        
        if !searchText.isEmpty {
            let lowerQuery = searchText.lowercased()
            filtered = filtered.filter { item in
                (item.content?.lowercased().contains(lowerQuery) ?? false) ||
                (item.application?.lowercased().contains(lowerQuery) ?? false)
            }
        }
        
        filtered.sort { $0.pinned && !$1.pinned }
        return filtered
    }
    
    private func isCode(_ text: String) -> Bool {
        let codeIndicators = ["func ", "var ", "let ", "import ", "class ", "struct ", "def ", "class:", "<html>", "<?php", "SELECT "]
        for indicator in codeIndicators {
            if text.contains(indicator) { return true }
        }
        return false
    }
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                TextField("Search...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
                    .padding(.top, 12)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(categories, id: \.self) { category in
                            Button(action: { selectedCategory = category }) {
                                Text(category)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 4)
                                    .background(selectedCategory == category ? Color.accentColor : Color.clear)
                                    .foregroundColor(selectedCategory == category ? .white : .primary)
                                    .cornerRadius(8)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 8)
            }
            .background(Color(NSColor.windowBackgroundColor).opacity(0.8))
            
            Divider()
            
            List(selection: $selection) {
                ForEach(Array(filteredItems.enumerated()), id: \.element.id) { index, item in
                    ClipboardItemRow(item: item, index: index)
                        .tag(item.id)
                }
            }
            .listStyle(PlainListStyle())
            .onAppear {
                if selection == nil, let first = filteredItems.first {
                    selection = first.id
                }
            }
            .onChange(of: filteredItems) { _, newValue in
                if let first = newValue.first, selection == nil {
                    selection = first.id
                }
            }
        }
        .onExitCommand {
            WindowManager.shared.hide()
        }
        .background(Color.clear)
    }
}
