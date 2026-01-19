import SceneKit
import UIKit

/// 入り口3Dシーン
class Entrance3DScene: Base3DGameScene {

    override var sceneType: SceneType { .entrance }

    // MARK: - Interactive Objects

    private var doorNode: Door3DNode?
    private var posterNode: Poster3DNode?
    private var safeNode: Safe3DNode?
    private var shopEnterNode: ShopEnter3DNode?

    // MARK: - Room Dimensions
    private let roomWidth: CGFloat = 4.0
    private let roomHeight: CGFloat = 3.0
    private let roomDepth: CGFloat = 4.0

    // MARK: - Setup

    override func setupRoom() {
        // 基本の部屋を作成
        let room = Room3DBuilder.buildRoom(width: roomWidth, height: roomHeight, depth: roomDepth)
        rootNode.addChildNode(room)

        // のれんを追加（入り口上部）
        let noren = Room3DBuilder.buildNoren()
        noren.position = SCNVector3(0, 2.3, -roomDepth / 2 + 0.5)
        rootNode.addChildNode(noren)

        // 看板を追加
        let sign = Room3DBuilder.buildSignboard(text: "駄菓子屋")
        sign.position = SCNVector3(0, 2.5, -roomDepth / 2 + 0.1)
        rootNode.addChildNode(sign)
    }

    override func setupInteractiveObjects() {
        setupDoor()
        setupPoster()
        setupSafe()
        setupShopEntrance()
    }

    /// 出口の扉をセットアップ（左壁）
    private func setupDoor() {
        let door = Door3DNode()
        door.position = SCNVector3(-roomWidth / 2 + 0.03, 0, 0)
        door.eulerAngles = SCNVector3(0, CGFloat.pi / 2, 0)
        addInteractiveNode(door)
        doorNode = door
    }

    /// ポスターをセットアップ（後壁）
    private func setupPoster() {
        let poster = Poster3DNode()
        poster.position = SCNVector3(1.0, 1.5, -roomDepth / 2 + 0.02)
        addInteractiveNode(poster)
        posterNode = poster
    }

    /// 金庫をセットアップ（ポスターの裏、初期状態は非表示）
    private func setupSafe() {
        let safe = Safe3DNode()
        safe.position = SCNVector3(1.0, 1.2, -roomDepth / 2 + 0.1)
        safe.isHidden = true
        safe.isEnabled = false
        addInteractiveNode(safe)
        safeNode = safe
    }

    /// 店内への入り口をセットアップ（後壁の中央）
    private func setupShopEntrance() {
        let entrance = ShopEnter3DNode()
        entrance.position = SCNVector3(0, 0, -roomDepth / 2 + 0.03)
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

// MARK: - Door3DNode (出口の扉)

class Door3DNode: Interactive3DNode {

    init() {
        super.init(objectID: "exit_door")
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        let door = Room3DBuilder.buildDoor(width: 0.9, height: 2.0, color: .brown)
        addChildNode(door)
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

// MARK: - Poster3DNode (ポスター)

class Poster3DNode: Interactive3DNode {

    init() {
        super.init(objectID: "poster")
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        // ボンカレーポスター（黄色系）
        let poster = Room3DBuilder.buildPoster(width: 0.5, height: 0.7, color: UIColor.systemYellow)
        addChildNode(poster)

        // テキスト「ボンカレー」を追加
        let textGeometry = SCNText(string: "ボンカレー", extrusionDepth: 0.005)
        textGeometry.font = UIFont.boldSystemFont(ofSize: 0.06)
        textGeometry.firstMaterial?.diffuse.contents = UIColor.brown

        let textNode = SCNNode(geometry: textGeometry)
        let (min, max) = textGeometry.boundingBox
        let textWidth = max.x - min.x
        textNode.position = SCNVector3(-CGFloat(textWidth) / 2, -0.1, 0.01)
        addChildNode(textNode)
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

// MARK: - Safe3DNode (金庫)

class Safe3DNode: Interactive3DNode {

    init() {
        super.init(objectID: "safe")
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        let safe = Room3DBuilder.buildSafe(size: 0.3)
        addChildNode(safe)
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

// MARK: - ShopEnter3DNode (店内への矢印ナビゲーション)

class ShopEnter3DNode: Interactive3DNode {

    init() {
        super.init(objectID: "shop_enter")
        setupGeometry()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGeometry() {
        // 矢印ナビゲーションUI（上向き＝奥へ進む）
        let arrow = Room3DBuilder.buildNavigationArrow(direction: "up", label: "店内へ")
        arrow.position = SCNVector3(0, 0.5, 0)
        addChildNode(arrow)
    }

    override func onTap(with gameState: GameState) -> InteractionResult {
        return .changeScene(.shopInside)
    }
}
