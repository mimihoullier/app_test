import SceneKit
import UIKit

/// 店内3Dシーン
class ShopInside3DScene: Base3DGameScene {

    override var sceneType: SceneType { .shopInside }

    // MARK: - Interactive Objects

    private var registerNode: Register3DNode?
    private var candyJarRedNode: CandyJar3DNode?
    private var candyJarBlueNode: CandyJar3DNode?
    private var candyJarYellowNode: CandyJar3DNode?
    private var radioNode: Radio3DNode?
    private var newspaperNode: Newspaper3DNode?
    private var colorMemoNode: ColorMemo3DNode?
    private var exitToEntranceNode: ExitToEntrance3DNode?

    /// 飴瓶タップの順番を記録
    private var candyTapSequence: [String] = []

    // MARK: - Room Dimensions
    private let roomWidth: CGFloat = 5.0
    private let roomHeight: CGFloat = 3.0
    private let roomDepth: CGFloat = 5.0

    // MARK: - Setup

    override func setupRoom() {
        // 基本の部屋を作成
        let room = Room3DBuilder.buildRoom(width: roomWidth, height: roomHeight, depth: roomDepth)
        rootNode.addChildNode(room)

        // カウンターを追加
        let counter = Room3DBuilder.buildCounter(width: 2.0, height: 0.9, depth: 0.6)
        counter.position = SCNVector3(roomWidth / 2 - 1.2, 0, 0)
        rootNode.addChildNode(counter)

        // 棚を追加（左側）
        let shelf1 = Room3DBuilder.buildShelf(width: 1.0, height: 1.5, depth: 0.4)
        shelf1.position = SCNVector3(-roomWidth / 2 + 0.6, 0, -roomDepth / 2 + 0.5)
        rootNode.addChildNode(shelf1)

        // 棚を追加（後ろ側）
        let shelf2 = Room3DBuilder.buildShelf(width: 1.5, height: 1.8, depth: 0.4)
        shelf2.position = SCNVector3(0, 0, -roomDepth / 2 + 0.3)
        rootNode.addChildNode(shelf2)

        // 駄菓子ボックス（床に配置）
        for i in 0..<3 {
            let box = SCNBox(width: 0.4, height: 0.3, length: 0.3, chamferRadius: 0.02)
            box.firstMaterial?.diffuse.contents = [UIColor.red, UIColor.blue, UIColor.green][i]

            let boxNode = SCNNode(geometry: box)
            boxNode.position = SCNVector3(-1.0 + CGFloat(i) * 0.5, 0.15, roomDepth / 2 - 0.5)
            rootNode.addChildNode(boxNode)
        }
    }

    override func setupInteractiveObjects() {
        setupRegister()
        setupCandyJars()
        setupRadio()
        setupNewspaper()
        setupColorMemo()
        setupExitToEntrance()
    }

    /// レジスターをセットアップ
    private func setupRegister() {
        let register = Register3DNode()
        register.position = SCNVector3(roomWidth / 2 - 1.2, 0.9, 0.1)
        addInteractiveNode(register)
        registerNode = register
    }

    /// 飴瓶をセットアップ
    private func setupCandyJars() {
        // 赤い飴瓶
        let redJar = CandyJar3DNode(candyColor: .red, objectID: "candy_red")
        redJar.position = SCNVector3(-0.4, 1.2, -roomDepth / 2 + 0.5)
        redJar.onTapHandler = { [weak self] in self?.handleCandyTap("red") }
        addInteractiveNode(redJar)
        candyJarRedNode = redJar

        // 青い飴瓶
        let blueJar = CandyJar3DNode(candyColor: .blue, objectID: "candy_blue")
        blueJar.position = SCNVector3(0, 1.2, -roomDepth / 2 + 0.5)
        blueJar.onTapHandler = { [weak self] in self?.handleCandyTap("blue") }
        addInteractiveNode(blueJar)
        candyJarBlueNode = blueJar

        // 黄色い飴瓶
        let yellowJar = CandyJar3DNode(candyColor: .yellow, objectID: "candy_yellow")
        yellowJar.position = SCNVector3(0.4, 1.2, -roomDepth / 2 + 0.5)
        yellowJar.onTapHandler = { [weak self] in self?.handleCandyTap("yellow") }
        addInteractiveNode(yellowJar)
        candyJarYellowNode = yellowJar
    }

    /// ラジオをセットアップ
    private func setupRadio() {
        let radio = Radio3DNode()
        radio.position = SCNVector3(-roomWidth / 2 + 0.6, 0.6, -roomDepth / 2 + 0.5)
        addInteractiveNode(radio)
        radioNode = radio
    }

    /// 新聞をセットアップ
    private func setupNewspaper() {
        let newspaper = Newspaper3DNode()
        newspaper.position = SCNVector3(roomWidth / 2 - 0.8, 0.92, -0.3)
        addInteractiveNode(newspaper)
        newspaperNode = newspaper
    }

    /// 色メモをセットアップ（レジの近く）
    private func setupColorMemo() {
        let memo = ColorMemo3DNode()
        memo.position = SCNVector3(roomWidth / 2 - 1.5, 0.92, 0.2)
        addInteractiveNode(memo)
        colorMemoNode = memo
    }

    /// 入り口への出口をセットアップ
    private func setupExitToEntrance() {
        let exit = ExitToEntrance3DNode()
        exit.position = SCNVector3(0, 0, roomDepth / 2 - 0.03)
        addInteractiveNode(exit)
        exitToEntranceNode = exit
    }

    // MARK: - Candy Puzzle

    /// 飴瓶タップを処理
    private func handleCandyTap(_ color: String) {
        guard let gameState = gameState, !gameState.isCandyPuzzleSolved else { return }

        candyTapSequence.append(color)

        // 正解の順番: 赤→青→黄→赤
        let correctSequence = ["red", "blue", "yellow", "red"]

        if candyTapSequence.count == correctSequence.count {
            if candyTapSequence == correctSequence {
                // 正解！
                gameState.isCandyPuzzleSolved = true
                gameState.processResult(.sequence([
                    .message("カチッ！飴瓶の下から何かが出てきた！"),
                    .acquireItem(.rustyKey)
                ]))
            } else {
                // 不正解
                candyTapSequence = []
                gameState.processResult(.message("何も起こらなかった..."))
            }
        }
    }

    // MARK: - Refresh

    override func refreshScene() {
        guard let gameState = gameState else { return }

        // 新聞を取得済みなら非表示
        if gameState.hasItem(.newspaper) {
            newspaperNode?.isHidden = true
            newspaperNode?.isEnabled = false
        }

        // 色メモを取得済みなら非表示
        if gameState.hasItem(.colorMemo) {
            colorMemoNode?.isHidden = true
            colorMemoNode?.isEnabled = false
        }
    }
}

// MARK: - Register3DNode (レジスター)

class Register3DNode: Interactive3DNode {

    init() {
        super.init(objectID: "register")
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        let register = Room3DBuilder.buildRegister()
        addChildNode(register)
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.isRegisterOpen {
            return .message("レジはもう空だ。")
        } else {
            return .showPuzzle(.registerCode)
        }
    }
}

// MARK: - CandyJar3DNode (飴瓶)

class CandyJar3DNode: Interactive3DNode {

    var onTapHandler: (() -> Void)?
    private let candyColor: UIColor

    init(candyColor: UIColor, objectID: String) {
        self.candyColor = candyColor
        super.init(objectID: objectID)
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        let jar = Room3DBuilder.buildCandyJar(color: candyColor)
        addChildNode(jar)
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.isCandyPuzzleSolved {
            return .message("色とりどりの飴が入っている。")
        }
        onTapHandler?()
        return .none
    }
}

// MARK: - Radio3DNode (ラジオ)

class Radio3DNode: Interactive3DNode {

    init() {
        super.init(objectID: "radio")
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        let radio = Room3DBuilder.buildRadio()
        addChildNode(radio)
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.isRadioPuzzleSolved {
            return .message("ラジオからは心地よい音楽が流れている。")
        } else {
            return .showPuzzle(.radioFrequency)
        }
    }
}

// MARK: - Newspaper3DNode (新聞)

class Newspaper3DNode: Interactive3DNode {

    init() {
        super.init(objectID: "newspaper")
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        let newspaper = Room3DBuilder.buildNewspaper()
        addChildNode(newspaper)

        // ヒントテキスト「3-7-2」を追加
        let textGeometry = SCNText(string: "3-7-2", extrusionDepth: 0.002)
        textGeometry.font = UIFont.boldSystemFont(ofSize: 0.03)
        textGeometry.firstMaterial?.diffuse.contents = UIColor.black

        let textNode = SCNNode(geometry: textGeometry)
        textNode.position = SCNVector3(-0.05, 0.006, 0.05)
        textNode.eulerAngles = SCNVector3(-CGFloat.pi / 2, 0, 0)
        addChildNode(textNode)
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.hasItem(.newspaper) {
            return .none
        }
        return .acquireItem(.newspaper)
    }
}

// MARK: - ColorMemo3DNode (色メモ)

class ColorMemo3DNode: Interactive3DNode {

    init() {
        super.init(objectID: "color_memo")
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        let memo = Room3DBuilder.buildMemo(color: .white)
        addChildNode(memo)

        // 色順のヒント（赤→青→黄→赤）を色で表現
        let colors: [UIColor] = [.red, .blue, .yellow, .red]
        for (index, color) in colors.enumerated() {
            let dot = SCNSphere(radius: 0.01)
            dot.firstMaterial?.diffuse.contents = color

            let dotNode = SCNNode(geometry: dot)
            dotNode.position = SCNVector3(-0.03 + CGFloat(index) * 0.02, 0.006, 0)
            addChildNode(dotNode)
        }
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.hasItem(.colorMemo) {
            return .none
        }
        return .acquireItem(.colorMemo)
    }
}

// MARK: - ExitToEntrance3DNode (入り口への矢印ナビゲーション)

class ExitToEntrance3DNode: Interactive3DNode {

    init() {
        super.init(objectID: "exit_to_entrance")
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        // 矢印ナビゲーションUI（下向き＝手前に戻る）
        let arrow = Room3DBuilder.buildNavigationArrow(direction: "down", label: "入り口へ")
        arrow.position = SCNVector3(0, 0.5, 0)
        // カメラ側を向くように回転
        arrow.eulerAngles = SCNVector3(0, Float.pi, 0)
        addChildNode(arrow)
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        return .changeScene(.entrance)
    }
}
