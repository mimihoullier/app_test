import Foundation

/// インタラクションの結果
enum InteractionResult {
    /// メッセージを表示
    case message(String)

    /// アイテムを取得
    case acquireItem(ItemID)

    /// シーンを変更
    case changeScene(SceneType)

    /// パズルUIを表示
    case showPuzzle(PuzzleType)

    /// アイテム詳細を表示
    case showItemDetail(ItemID)

    /// 複数の結果を順番に実行
    case sequence([InteractionResult])

    /// ゲームクリア
    case gameComplete

    /// 何も起きない
    case none
}

/// パズルの種類
enum PuzzleType {
    case registerCode      // レジの暗証番号
    case candySequence     // 飴瓶の順番
    case radioFrequency    // ラジオの周波数
}
