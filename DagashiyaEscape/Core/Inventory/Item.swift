import Foundation

/// アイテムの識別子
enum ItemID: String, Codable, CaseIterable {
    case rustyKey = "rusty_key"           // 錆びた鍵
    case escapeKey = "escape_key"         // 脱出の鍵
    case newspaper = "newspaper"          // 新聞（ヒント: 3-7-2）
    case colorMemo = "color_memo"         // 色順メモ
    case posterHint = "poster_hint"       // ポスターのメモ
    case candyRed = "candy_red"           // 赤い飴
    case candyBlue = "candy_blue"         // 青い飴
    case candyYellow = "candy_yellow"     // 黄色い飴
}

/// ゲーム内アイテム
struct Item: Identifiable, Codable, Equatable {
    let id: ItemID
    let name: String
    let description: String
    let imageName: String
    let detailImageName: String?
    let hint: String?

    static func == (lhs: Item, rhs: Item) -> Bool {
        lhs.id == rhs.id
    }
}
