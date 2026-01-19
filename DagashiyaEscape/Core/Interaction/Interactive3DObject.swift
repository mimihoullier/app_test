import SceneKit

/// 3Dインタラクティブオブジェクトプロトコル
protocol Interactive3DObject: AnyObject {
    /// オブジェクトの識別子
    var objectID: String { get }

    /// オブジェクトが有効かどうか
    var isEnabled: Bool { get set }

    /// タップされた時の処理
    func onTap(with gameState: GameState) -> InteractionResult

    /// 選択されたアイテムを使用した時の処理
    func onUseItem(_ item: Item, with gameState: GameState) -> InteractionResult
}

/// デフォルト実装
extension Interactive3DObject {
    func onUseItem(_ item: Item, with gameState: GameState) -> InteractionResult {
        return .message("ここでは使えないようだ...")
    }
}

/// SceneKitノードとして実装されるインタラクティブオブジェクト
class Interactive3DNode: SCNNode, Interactive3DObject {
    let objectID: String
    var isEnabled: Bool = true

    init(objectID: String) {
        self.objectID = objectID
        super.init()
        self.name = objectID
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func onTap(with gameState: GameState) -> InteractionResult {
        return .none
    }

    func onUseItem(_ item: Item, with gameState: GameState) -> InteractionResult {
        return .message("ここでは使えないようだ...")
    }
}
