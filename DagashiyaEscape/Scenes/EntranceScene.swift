import SpriteKit

/// 入り口シーン
class EntranceScene: BaseGameScene {

    override var sceneType: SceneType { .entrance }

    // MARK: - Interactive Objects

    private var doorNode: DoorNode?
    private var posterNode: PosterNode?
    private var safeNode: SafeNode?
    private var shopEnterNode: ShopEnterNode?

    // MARK: - Setup

    override func setupInteractiveObjects() {
        setupDoor()
        setupPoster()
        setupSafe()
        setupShopEntrance()
    }

    /// 出口の扉をセットアップ
    private func setupDoor() {
        let door = DoorNode(size: CGSize(width: 120, height: 200))
        door.position = CGPoint(x: size.width * 0.2, y: size.height * 0.5)
        door.zPosition = 10
        addInteractiveNode(door)
        doorNode = door
    }

    /// ポスターをセットアップ
    private func setupPoster() {
        let poster = PosterNode(size: CGSize(width: 80, height: 100))
        poster.position = CGPoint(x: size.width * 0.7, y: size.height * 0.6)
        poster.zPosition = 10
        addInteractiveNode(poster)
        posterNode = poster
    }

    /// 金庫をセットアップ（ポスターの裏、初期状態は非表示）
    private func setupSafe() {
        let safe = SafeNode(size: CGSize(width: 60, height: 60))
        safe.position = CGPoint(x: size.width * 0.7, y: size.height * 0.6)
        safe.zPosition = 5
        safe.isHidden = true
        safe.isEnabled = false
        addInteractiveNode(safe)
        safeNode = safe
    }

    /// 店内への入り口をセットアップ
    private func setupShopEntrance() {
        let entrance = ShopEnterNode(size: CGSize(width: 150, height: 250))
        entrance.position = CGPoint(x: size.width * 0.5, y: size.height * 0.45)
        entrance.zPosition = 10
        addInteractiveNode(entrance)
        shopEnterNode = entrance
    }

    // MARK: - Refresh

    override func refreshScene() {
        guard let gameState = gameState else { return }

        // ポスターが移動済みなら金庫を表示
        if gameState.isPosterMoved {
            posterNode?.isHidden = true
            posterNode?.isEnabled = false
            safeNode?.isHidden = false
            safeNode?.isEnabled = true
        }
    }
}

// MARK: - Door Node (出口の扉)

class DoorNode: InteractiveNode {

    init(size: CGSize) {
        super.init(objectID: "exit_door", texture: nil, size: size)
        self.color = UIColor.brown
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.hasItem(.escapeKey) {
            return .message("脱出の鍵を使いますか？")
        } else {
            return .message("扉には鍵がかかっている。鍵が必要だ...")
        }
    }

    override func onUseItem(_ item: Item, with gameState: GameState) -> InteractionResult {
        if item.id == .escapeKey {
            return .gameComplete
        } else {
            return .message("この鍵は合わないようだ...")
        }
    }
}

// MARK: - Poster Node (ポスター)

class PosterNode: InteractiveNode {

    init(size: CGSize) {
        super.init(objectID: "poster", texture: nil, size: size)
        self.color = UIColor.systemYellow
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.hasItem(.posterHint) {
            gameState.isPosterMoved = true
            return .sequence([
                .message("ポスターを動かすと...壁に金庫が隠されていた！"),
            ])
        } else {
            return .message("古びた昭和のポスターだ。「ボンカレー」と書いてある。")
        }
    }
}

// MARK: - Safe Node (金庫)

class SafeNode: InteractiveNode {

    init(size: CGSize) {
        super.init(objectID: "safe", texture: nil, size: size)
        self.color = UIColor.darkGray
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        if gameState.isSafeOpen {
            return .message("金庫はもう空だ。")
        } else {
            return .message("金庫には鍵穴がある。錆びた鍵が使えそうだ。")
        }
    }

    override func onUseItem(_ item: Item, with gameState: GameState) -> InteractionResult {
        if item.id == .rustyKey && !gameState.isSafeOpen {
            gameState.isSafeOpen = true
            gameState.removeItem(.rustyKey)
            return .sequence([
                .message("錆びた鍵で金庫が開いた！中にメモが入っていた。"),
                .acquireItem(.posterHint)
            ])
        } else if gameState.isSafeOpen {
            return .message("金庫はもう空だ。")
        } else {
            return .message("この鍵は合わないようだ...")
        }
    }
}

// MARK: - Shop Enter Node (店内への入り口)

class ShopEnterNode: InteractiveNode {

    init(size: CGSize) {
        super.init(objectID: "shop_enter", texture: nil, size: size)
        self.color = UIColor.systemTeal.withAlphaComponent(0.3)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        return .changeScene(.shopInside)
    }
}
