import SwiftUI
import SceneKit

/// SceneKit用UIViewRepresentable
struct SceneKitContainerView: UIViewRepresentable {
    let scene: Base3DGameScene

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = scene
        scnView.allowsCameraControl = false // カメラは固定
        scnView.showsStatistics = false
        scnView.backgroundColor = UIColor.black
        scnView.antialiasingMode = .multisampling4X

        // タップジェスチャーを追加
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        scnView.addGestureRecognizer(tapGesture)

        return scnView
    }

    func updateUIView(_ scnView: SCNView, context: Context) {
        scnView.scene = scene
        context.coordinator.scene = scene
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(scene: scene)
    }

    class Coordinator: NSObject {
        var scene: Base3DGameScene

        init(scene: Base3DGameScene) {
            self.scene = scene
        }

        @objc func handleTap(_ gestureRecognizer: UITapGestureRecognizer) {
            guard let scnView = gestureRecognizer.view as? SCNView else { return }
            let location = gestureRecognizer.location(in: scnView)
            scene.handleTap(at: location, in: scnView)
        }
    }
}

/// メインのゲームコンテナビュー
struct GameContainerView: View {
    @ObservedObject var gameState = GameState.shared

    /// 現在の3Dシーン
    @State private var current3DScene: Base3DGameScene?

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // SceneKitシーン
                if let scene = current3DScene {
                    SceneKitContainerView(scene: scene)
                        .ignoresSafeArea()
                }

                // UIオーバーレイ
                VStack {
                    // シーン名表示
                    HStack {
                        Text(gameState.currentScene.displayName)
                            .font(.headline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.black.opacity(0.6))
                            .foregroundColor(.white)
                            .cornerRadius(8)

                        Spacer()

                        // メニューボタン
                        Button(action: saveGame) {
                            Image(systemName: "square.and.arrow.down")
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Color.black.opacity(0.6))
                                .cornerRadius(8)
                        }
                    }
                    .padding()

                    Spacer()

                    // インベントリバー
                    InventoryBarView(gameState: gameState)
                        .padding(.bottom, 20)
                }

                // メッセージオーバーレイ
                if let message = gameState.currentMessage {
                    MessageView(message: message) {
                        gameState.dismissMessage()
                    }
                }

                // パズルオーバーレイ
                if let puzzle = gameState.currentPuzzle {
                    puzzleView(for: puzzle)
                }

                // アイテム詳細オーバーレイ
                if let item = gameState.showingItemDetail {
                    ItemDetailView(item: item) {
                        gameState.showingItemDetail = nil
                    }
                }

                // ゲームクリア画面
                if gameState.isGameComplete {
                    GameCompleteView {
                        gameState.reset()
                        updateScene(for: .entrance)
                    }
                }
            }
        }
        .onAppear {
            loadOrCreateScene()
        }
        .onChange(of: gameState.currentScene) { _ in
            updateSceneForCurrentState()
        }
    }

    /// 初回ロード時にシーンを作成
    private func loadOrCreateScene() {
        updateScene(for: gameState.currentScene)
    }

    /// 現在の状態に基づいてシーンを更新
    private func updateSceneForCurrentState() {
        updateScene(for: gameState.currentScene)
    }

    /// シーンを更新
    private func updateScene(for sceneType: SceneType) {
        let scene: Base3DGameScene

        switch sceneType {
        case .entrance:
            scene = Entrance3DScene()
        case .shopInside:
            scene = ShopInside3DScene()
        }

        scene.gameState = gameState
        current3DScene = scene

        // 少し遅延してrefreshSceneを呼ぶ（シーンの初期化完了後）
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            scene.refreshScene()
        }
    }

    /// パズルビューを返す
    @ViewBuilder
    private func puzzleView(for puzzle: PuzzleType) -> some View {
        switch puzzle {
        case .registerCode:
            RegisterCodePuzzleView(gameState: gameState)
        case .candySequence:
            // 飴瓶パズルはシーン内で処理
            EmptyView()
        case .radioFrequency:
            RadioFrequencyPuzzleView(gameState: gameState)
        }
    }

    /// ゲームをセーブ
    private func saveGame() {
        if SaveManager.shared.save(gameState: gameState) {
            gameState.showMessage("セーブしました！")
        } else {
            gameState.showMessage("セーブに失敗しました...")
        }
    }
}

// MARK: - Register Code Puzzle View

struct RegisterCodePuzzleView: View {
    @ObservedObject var gameState: GameState
    @State private var inputCode: [Int] = []

    private let correctCode = [3, 7, 2]

    var body: some View {
        ZStack {
            // 背景
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    gameState.dismissPuzzle()
                }

            VStack(spacing: 20) {
                Text("レジスター")
                    .font(.title2)
                    .foregroundColor(.white)

                // コード表示
                HStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { index in
                        Text(index < inputCode.count ? "\(inputCode[index])" : "-")
                            .font(.system(size: 32, weight: .bold, design: .monospaced))
                            .frame(width: 50, height: 50)
                            .background(Color.gray.opacity(0.3))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                }

                // テンキー
                VStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 10) {
                            ForEach(1...3, id: \.self) { col in
                                let number = row * 3 + col
                                Button(action: { addNumber(number) }) {
                                    Text("\(number)")
                                        .font(.title)
                                        .frame(width: 60, height: 60)
                                        .background(Color.gray)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                    HStack(spacing: 10) {
                        Button(action: clearCode) {
                            Text("C")
                                .font(.title)
                                .frame(width: 60, height: 60)
                                .background(Color.red)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                        Button(action: { addNumber(0) }) {
                            Text("0")
                                .font(.title)
                                .frame(width: 60, height: 60)
                                .background(Color.gray)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                        Button(action: submitCode) {
                            Text("OK")
                                .font(.title)
                                .frame(width: 60, height: 60)
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                        }
                    }
                }

                Button("閉じる") {
                    gameState.dismissPuzzle()
                }
                .foregroundColor(.white)
                .padding(.top)
            }
            .padding(30)
            .background(Color.black.opacity(0.8))
            .cornerRadius(16)
        }
    }

    private func addNumber(_ number: Int) {
        if inputCode.count < 3 {
            inputCode.append(number)
        }
    }

    private func clearCode() {
        inputCode = []
    }

    private func submitCode() {
        if inputCode == correctCode {
            gameState.isRegisterOpen = true
            gameState.dismissPuzzle()
            gameState.addItem(.colorMemo)
            gameState.showMessage("レジが開いた！中に色のメモが入っていた。")
        } else {
            inputCode = []
            gameState.showMessage("暗証番号が違うようだ...")
        }
    }
}

// MARK: - Radio Frequency Puzzle View

struct RadioFrequencyPuzzleView: View {
    @ObservedObject var gameState: GameState
    @State private var frequency: Double = 500

    private let correctFrequency: Double = 594

    var body: some View {
        ZStack {
            // 背景
            Color.black.opacity(0.7)
                .ignoresSafeArea()
                .onTapGesture {
                    gameState.dismissPuzzle()
                }

            VStack(spacing: 20) {
                Text("ラジオ")
                    .font(.title2)
                    .foregroundColor(.white)

                // 周波数表示
                Text("\(Int(frequency)) kHz")
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundColor(.green)
                    .padding()
                    .background(Color.black)
                    .cornerRadius(8)

                // ダイヤル
                Slider(value: $frequency, in: 500...700, step: 1)
                    .accentColor(.green)
                    .padding(.horizontal, 40)

                HStack {
                    Text("500")
                        .foregroundColor(.gray)
                    Spacer()
                    Text("700")
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 40)

                Button(action: tuneRadio) {
                    Text("チューニング")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(8)
                }

                Button("閉じる") {
                    gameState.dismissPuzzle()
                }
                .foregroundColor(.white)
                .padding(.top)
            }
            .padding(30)
            .background(Color.black.opacity(0.8))
            .cornerRadius(16)
        }
    }

    private func tuneRadio() {
        if abs(frequency - correctFrequency) < 2 {
            gameState.isRadioPuzzleSolved = true
            gameState.dismissPuzzle()
            gameState.addItem(.escapeKey)
            gameState.showMessage("「ピンポーン！正解は594kHz、NHKラジオ第一です！」\nラジオの下から金色の鍵が出てきた！")
        } else {
            gameState.showMessage("ザザザ...何も聞こえない...")
        }
    }
}

// MARK: - Game Complete View

struct GameCompleteView: View {
    var onRestart: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.9)
                .ignoresSafeArea()

            VStack(spacing: 30) {
                Text("脱出成功！")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.yellow)

                Text("おめでとうございます！\n昭和の駄菓子屋から無事脱出しました。")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)

                Button(action: onRestart) {
                    Text("もう一度遊ぶ")
                        .font(.headline)
                        .foregroundColor(.black)
                        .padding()
                        .background(Color.yellow)
                        .cornerRadius(8)
                }
            }
        }
    }
}
