import SwiftUI

/// ルートビュー
struct ContentView: View {
    @State private var showingGame = false
    @State private var hasSaveData = SaveManager.shared.hasSaveData()

    var body: some View {
        if showingGame {
            GameContainerView()
                .preferredColorScheme(.dark)
        } else {
            TitleView(
                hasSaveData: hasSaveData,
                onNewGame: startNewGame,
                onContinue: continueGame
            )
            .preferredColorScheme(.dark)
        }
    }

    private func startNewGame() {
        GameState.shared.reset()
        SaveManager.shared.deleteSave()
        showingGame = true
    }

    private func continueGame() {
        if SaveManager.shared.load(into: GameState.shared) {
            showingGame = true
        } else {
            startNewGame()
        }
    }
}

/// タイトル画面
struct TitleView: View {
    let hasSaveData: Bool
    let onNewGame: () -> Void
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            // 背景
            LinearGradient(
                colors: [Color.brown.opacity(0.8), Color.black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                // タイトル
                VStack(spacing: 8) {
                    Text("昭和")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.yellow)

                    Text("駄菓子屋脱出")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(.white)

                    Text("〜懐かしの店からの脱出〜")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }

                Spacer()

                // ボタン
                VStack(spacing: 16) {
                    if hasSaveData {
                        Button(action: onContinue) {
                            Text("つづきから")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(width: 200, height: 50)
                                .background(Color.orange)
                                .cornerRadius(12)
                        }
                    }

                    Button(action: onNewGame) {
                        Text("はじめから")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 200, height: 50)
                            .background(Color.blue)
                            .cornerRadius(12)
                    }
                }

                Spacer()

                // フッター
                Text("© 2024 Dagashiya Escape")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.bottom, 20)
            }
        }
    }
}

#Preview {
    ContentView()
}
