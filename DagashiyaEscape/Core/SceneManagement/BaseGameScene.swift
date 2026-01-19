import SpriteKit
import Combine

/// ゲームシーンの基底クラス
class BaseGameScene: SKScene {

    // MARK: - Properties

    /// ゲーム状態への参照
    weak var gameState: GameState?

    /// インタラクティブオブジェクトのリスト
    var interactiveObjects: [InteractiveNode] = []

    /// 背景ノード
    var backgroundNode: SKSpriteNode?

    /// シーンタイプ
    var sceneType: SceneType {
        fatalError("Subclasses must override sceneType")
    }

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        setupBackground()
        setupInteractiveObjects()
    }

    // MARK: - Setup

    /// 背景をセットアップ
    func setupBackground() {
        let background = SKSpriteNode(color: .gray, size: size)
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.zPosition = -100
        background.name = "background"

        // 背景画像を試みる（なければグレー背景）
        if let texture = loadTexture(named: sceneType.backgroundImageName) {
            background.texture = texture
            background.size = size
        }

        addChild(background)
        backgroundNode = background
    }

    /// インタラクティブオブジェクトをセットアップ（サブクラスでオーバーライド）
    func setupInteractiveObjects() {
        // サブクラスで実装
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        handleTap(at: location)
    }

    /// タップを処理
    func handleTap(at location: CGPoint) {
        guard let gameState = gameState else { return }

        // インタラクティブオブジェクトをチェック
        for object in interactiveObjects {
            if object.isEnabled && object.hitArea.contains(location) {
                let result: InteractionResult

                // 選択中のアイテムがあれば使用を試みる
                if let selectedItem = gameState.selectedItem {
                    result = object.onUseItem(selectedItem, with: gameState)
                } else {
                    result = object.onTap(with: gameState)
                }

                gameState.processResult(result)
                return
            }
        }

        // 何もない場所をタップした場合、選択をクリア
        gameState.selectItem(nil)
    }

    // MARK: - Helper Methods

    /// テクスチャをロード
    func loadTexture(named name: String) -> SKTexture? {
        // まずAssets.xcassetsから試みる
        if let _ = UIImage(named: name) {
            return SKTexture(imageNamed: name)
        }
        return nil
    }

    /// インタラクティブノードを追加
    func addInteractiveNode(_ node: InteractiveNode) {
        addChild(node)
        interactiveObjects.append(node)
    }

    /// インタラクティブノードを削除
    func removeInteractiveNode(withID objectID: String) {
        if let index = interactiveObjects.firstIndex(where: { $0.objectID == objectID }) {
            let node = interactiveObjects.remove(at: index)
            node.removeFromParent()
        }
    }

    /// デバッグ用：タップ領域を可視化
    func showDebugAreas() {
        for object in interactiveObjects {
            let debugRect = SKShapeNode(rect: object.hitArea)
            debugRect.strokeColor = .red
            debugRect.lineWidth = 2
            debugRect.fillColor = .clear
            debugRect.zPosition = 1000
            addChild(debugRect)
        }
    }

    // MARK: - Scene Refresh

    /// シーンを更新（状態変更後に呼ぶ）
    func refreshScene() {
        // サブクラスでオーバーライドして状態に応じた表示更新を行う
    }
}
