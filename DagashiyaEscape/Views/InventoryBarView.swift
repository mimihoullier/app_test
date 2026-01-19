import SwiftUI

/// インベントリバービュー
struct InventoryBarView: View {
    @ObservedObject var gameState: GameState

    var body: some View {
        VStack(spacing: 8) {
            // 選択中アイテム表示
            if let selectedItem = gameState.selectedItem {
                HStack {
                    Text("選択中: \(selectedItem.name)")
                        .font(.caption)
                        .foregroundColor(.white)

                    Button(action: { gameState.selectItem(nil) }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.orange.opacity(0.8))
                .cornerRadius(12)
            }

            // インベントリスロット
            HStack(spacing: 8) {
                ForEach(0..<6, id: \.self) { index in
                    if index < gameState.inventory.count {
                        let item = gameState.inventory[index]
                        InventorySlotView(
                            item: item,
                            isSelected: gameState.selectedItem?.id == item.id,
                            onTap: { handleItemTap(item) },
                            onLongPress: { showItemDetail(item) }
                        )
                    } else {
                        EmptySlotView()
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.7))
            .cornerRadius(16)
        }
    }

    private func handleItemTap(_ item: Item) {
        if gameState.selectedItem?.id == item.id {
            // 既に選択中なら解除
            gameState.selectItem(nil)
        } else {
            // 選択する
            gameState.selectItem(item)
        }
    }

    private func showItemDetail(_ item: Item) {
        gameState.showingItemDetail = item
    }
}

/// インベントリスロットビュー
struct InventorySlotView: View {
    let item: Item
    let isSelected: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.orange : Color.gray.opacity(0.5))
                    .frame(width: 50, height: 50)

                // アイテムアイコン（画像があれば表示、なければプレースホルダー）
                if let image = UIImage(named: item.imageName) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                } else {
                    // プレースホルダーアイコン
                    itemPlaceholderIcon(for: item)
                }

                if isSelected {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.yellow, lineWidth: 3)
                        .frame(width: 50, height: 50)
                }
            }
        }
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.5)
                .onEnded { _ in onLongPress() }
        )
    }

    @ViewBuilder
    private func itemPlaceholderIcon(for item: Item) -> some View {
        switch item.id {
        case .rustyKey:
            Image(systemName: "key.fill")
                .foregroundColor(.brown)
                .font(.title2)
        case .escapeKey:
            Image(systemName: "key.fill")
                .foregroundColor(.yellow)
                .font(.title2)
        case .newspaper:
            Image(systemName: "newspaper.fill")
                .foregroundColor(.gray)
                .font(.title2)
        case .colorMemo:
            Image(systemName: "note.text")
                .foregroundColor(.white)
                .font(.title2)
        case .posterHint:
            Image(systemName: "doc.text.fill")
                .foregroundColor(.yellow)
                .font(.title2)
        default:
            Image(systemName: "questionmark.square.fill")
                .foregroundColor(.white)
                .font(.title2)
        }
    }
}

/// 空のスロットビュー
struct EmptySlotView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.gray.opacity(0.3))
            .frame(width: 50, height: 50)
    }
}
