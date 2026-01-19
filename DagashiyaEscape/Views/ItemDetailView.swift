import SwiftUI

/// アイテム詳細ビュー
struct ItemDetailView: View {
    let item: Item
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            // 背景
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }

            VStack(spacing: 20) {
                // アイテム名
                Text(item.name)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                // アイテム画像
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 150, height: 150)

                    if let detailImage = item.detailImageName,
                       let image = UIImage(named: detailImage) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 130, height: 130)
                    } else {
                        itemIcon(for: item)
                    }
                }

                // 説明
                Text(item.description)
                    .font(.body)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                // ヒント（あれば）
                if let hint = item.hint {
                    VStack(spacing: 8) {
                        Text("メモ:")
                            .font(.caption)
                            .foregroundColor(.yellow)

                        Text(hint)
                            .font(.headline)
                            .foregroundColor(.yellow)
                            .padding(12)
                            .background(Color.yellow.opacity(0.2))
                            .cornerRadius(8)
                    }
                }

                // 閉じるボタン
                Button(action: onDismiss) {
                    Text("閉じる")
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                        .background(Color.gray)
                        .cornerRadius(8)
                }
                .padding(.top, 10)
            }
            .padding(30)
            .background(Color.black.opacity(0.9))
            .cornerRadius(20)
            .padding(40)
        }
    }

    @ViewBuilder
    private func itemIcon(for item: Item) -> some View {
        switch item.id {
        case .rustyKey:
            Image(systemName: "key.fill")
                .foregroundColor(.brown)
                .font(.system(size: 60))
        case .escapeKey:
            Image(systemName: "key.fill")
                .foregroundColor(.yellow)
                .font(.system(size: 60))
        case .newspaper:
            VStack(spacing: 4) {
                Image(systemName: "newspaper.fill")
                    .foregroundColor(.gray)
                    .font(.system(size: 50))
                Text("昭和47年\n3月72日")
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
        case .colorMemo:
            VStack(spacing: 4) {
                Image(systemName: "note.text")
                    .foregroundColor(.white)
                    .font(.system(size: 50))
                Text("赤→青→黄→赤")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        case .posterHint:
            VStack(spacing: 4) {
                Image(systemName: "doc.text.fill")
                    .foregroundColor(.yellow)
                    .font(.system(size: 50))
                Text("ポスターの裏を見よ")
                    .font(.caption)
                    .foregroundColor(.yellow)
            }
        default:
            Image(systemName: "questionmark.square.fill")
                .foregroundColor(.white)
                .font(.system(size: 60))
        }
    }
}
