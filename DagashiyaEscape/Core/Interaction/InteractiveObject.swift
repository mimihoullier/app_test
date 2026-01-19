import SpriteKit

/// インタラクティブオブジェクトプロトコル
protocol InteractiveObject: AnyObject {
    /// オブジェクトの識別子
    var objectID: String { get }

    /// タップ領域
    var hitArea: CGRect { get }

    /// オブジェクトが有効かどうか
    var isEnabled: Bool { get set }

    /// タップされた時の処理
    func onTap(with gameState: GameState) -> InteractionResult

    /// 選択されたアイテムを使用した時の処理
    func onUseItem(_ item: Item, with gameState: GameState) -> InteractionResult
}

/// デフォルト実装
extension InteractiveObject {
    func onUseItem(_ item: Item, with gameState: GameState) -> InteractionResult {
        return .message("ここでは使えないようだ...")
    }
}

/// SpriteKitノードとして実装されるインタラクティブオブジェクト
class InteractiveNode: SKSpriteNode, InteractiveObject {
    let objectID: String
    var hitArea: CGRect {
        return frame
    }
    var isEnabled: Bool = true

    init(objectID: String, texture: SKTexture?, size: CGSize) {
        self.objectID = objectID
        super.init(texture: texture, color: .clear, size: size)
        // isUserInteractionEnabledをfalseにして、シーンのtouchesBeganでタッチを処理する
        self.isUserInteractionEnabled = false
        self.name = objectID
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func onTap(with gameState: GameState) -> InteractionResult {
        return .none
    }

    func onUseItem(_ item: Item, with gameState: GameState) -> InteractionResult {
        return .message("ここでは使えないようだ...")
    }
}
