import SwiftUI

/// メッセージ表示ビュー
struct MessageView: View {
    let message: String
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            // 半透明背景
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    onDismiss()
                }

            VStack {
                Spacer()

                // メッセージボックス
                VStack(spacing: 16) {
                    Text(message)
                        .font(.body)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                    // タップで閉じる
                    Text("タップして閉じる")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.bottom, 16)
                }
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.black.opacity(0.9))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.2), value: message)
    }
}

// MARK: - Preview

#Preview {
    MessageView(message: "古びた昭和のポスターだ。「ボンカレー」と書いてある。") {
        print("Dismissed")
    }
}
