import SpriteKit

/// 店内シーン
class ShopInsideScene: BaseGameScene {

    override var sceneType: SceneType { .shopInside }

    // MARK: - Interactive Objects

    private var registerNode: RegisterNode?
    private var candyJarRedNode: CandyJarNode?
    private var candyJarBlueNode: CandyJarNode?
    private var candyJarYellowNode: CandyJarNode?
    private var radioNode: RadioNode?
    private var newspaperNode: NewspaperNode?
    private var colorMemoNode: ColorMemoNode?
    private var exitToEntranceNode: ExitToEntranceNode?

    /// 飴瓶タップの順番を記録
    private var candyTapSequence: [String] = []

    // MARK: - Setup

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
        let register = RegisterNode(size: CGSize(width: 100, height: 80))
        register.position = CGPoint(x: size.width * 0.8, y: size.height * 0.4)
        register.zPosition = 10
        addInteractiveNode(register)
        registerNode = register
    }

    /// 飴瓶をセットアップ
    private func setupCandyJars() {
        // 赤い飴瓶
        let redJar = CandyJarNode(color: .red, objectID: "candy_red", size: CGSize(width: 50, height: 70))
        redJar.position = CGPoint(x: size.width * 0.3, y: size.height * 0.6)
        redJar.zPosition = 10
        redJar.onTapHandler = { [weak self] in self?.handleCandyTap("red") }
        addInteractiveNode(redJar)
        candyJarRedNode = redJar

        // 青い飴瓶
        let blueJar = CandyJarNode(color: .blue, objectID: "candy_blue", size: CGSize(width: 50, height: 70))
        blueJar.position = CGPoint(x: size.width * 0.4, y: size.height * 0.6)
        blueJar.zPosition = 10
        blueJar.onTapHandler = { [weak self] in self?.handleCandyTap("blue") }
        addInteractiveNode(blueJar)
        candyJarBlueNode = blueJar

        // 黄色い飴瓶
        let yellowJar = CandyJarNode(color: .yellow, objectID: "candy_yellow", size: CGSize(width: 50, height: 70))
        yellowJar.position = CGPoint(x: size.width * 0.5, y: size.height * 0.6)
        yellowJar.zPosition = 10
        yellowJar.onTapHandler = { [weak self] in self?.handleCandyTap("yellow") }
        addInteractiveNode(yellowJar)
        candyJarYellowNode = yellowJar
    }

    /// ラジオをセットアップ
    private func setupRadio() {
        let radio = RadioNode(size: CGSize(width: 80, height: 50))
        radio.position = CGPoint(x: size.width * 0.2, y: size.height * 0.35)
        radio.zPosition = 10
        addInteractiveNode(radio)
        radioNode = radio
    }

    /// 新聞をセットアップ
    private func setupNewspaper() {
        let newspaper = NewspaperNode(size: CGSize(width: 60, height: 80))
        newspaper.position = CGPoint(x: size.width * 0.65, y: size.height * 0.25)
        newspaper.zPosition = 10
        addInteractiveNode(newspaper)
        newspaperNode = newspaper
    }

    /// 色メモをセットアップ（レジの近く）
    private func setupColorMemo() {
        let memo = ColorMemoNode(size: CGSize(width: 40, height: 40))
        memo.position = CGPoint(x: size.width * 0.75, y: size.height * 0.55)
        memo.zPosition = 10
        addInteractiveNode(memo)
        colorMemoNode = memo
    }

    /// 入り口への出口をセットアップ
    private func setupExitToEntrance() {
        let exit = ExitToEntranceNode(size: CGSize(width: 100, height: 200))
        exit.position = CGPoint(x: size.width * 0.1, y: size.height * 0.5)
        exit.zPosition = 10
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

// MARK: - Register Node (レジスター)

class RegisterNode: InteractiveNode {

    init(size: CGSize) {
        super.init(objectID: "register", texture: nil, size: size)
        self.color = UIColor.systemGray
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.isRegisterOpen {
            return .message("レジはもう空だ。")
        } else {
            return .showPuzzle(.registerCode)
        }
    }
}

// MARK: - Candy Jar Node (飴瓶)

class CandyJarNode: InteractiveNode {

    var onTapHandler: (() -> Void)?
    private let jarColor: UIColor

    init(color: UIColor, objectID: String, size: CGSize) {
        self.jarColor = color
        super.init(objectID: objectID, texture: nil, size: size)
        self.color = color.withAlphaComponent(0.7)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.isCandyPuzzleSolved {
            return .message("色とりどりの飴が入っている。")
        }
        onTapHandler?()
        return .none
    }
}

// MARK: - Radio Node (ラジオ)

class RadioNode: InteractiveNode {

    init(size: CGSize) {
        super.init(objectID: "radio", texture: nil, size: size)
        self.color = UIColor.brown
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.isRadioPuzzleSolved {
            return .message("ラジオからは心地よい音楽が流れている。")
        } else {
            return .showPuzzle(.radioFrequency)
        }
    }
}

// MARK: - Newspaper Node (新聞)

class NewspaperNode: InteractiveNode {

    init(size: CGSize) {
        super.init(objectID: "newspaper", texture: nil, size: size)
        self.color = UIColor.systemGray5
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.hasItem(.newspaper) {
            return .none
        }
        return .acquireItem(.newspaper)
    }
}

// MARK: - Color Memo Node (色メモ)

class ColorMemoNode: InteractiveNode {

    init(size: CGSize) {
        super.init(objectID: "color_memo", texture: nil, size: size)
        self.color = UIColor.white
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.hasItem(.colorMemo) {
            return .none
        }
        return .acquireItem(.colorMemo)
    }
}

// MARK: - Exit to Entrance Node (入り口への出口)

class ExitToEntranceNode: InteractiveNode {

    init(size: CGSize) {
        super.init(objectID: "exit_to_entrance", texture: nil, size: size)
        self.color = UIColor.systemTeal.withAlphaComponent(0.3)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        return .changeScene(.entrance)
    }
}
