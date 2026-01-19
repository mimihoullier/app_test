import Foundation

/// アイテムデータベース
final class ItemDatabase {
    static let shared = ItemDatabase()

    private let items: [ItemID: Item]

    private init() {
        items = [
            .rustyKey: Item(
                id: .rustyKey,
                name: "錆びた鍵",
                description: "古びた錆びた鍵。どこかの鍵穴に合いそうだ。",
                imageName: "item_rusty_key",
                detailImageName: "item_rusty_key_detail",
                hint: nil
            ),
            .escapeKey: Item(
                id: .escapeKey,
                name: "脱出の鍵",
                description: "金色に輝く鍵。入り口の扉に使えそうだ。",
                imageName: "item_escape_key",
                detailImageName: "item_escape_key_detail",
                hint: nil
            ),
            .newspaper: Item(
                id: .newspaper,
                name: "古新聞",
                description: "昭和の古い新聞。日付は昭和47年3月72日...？",
                imageName: "item_newspaper",
                detailImageName: "item_newspaper_detail",
                hint: "3-7-2"
            ),
            .colorMemo: Item(
                id: .colorMemo,
                name: "色のメモ",
                description: "「赤→青→黄→赤」と書かれたメモ。",
                imageName: "item_color_memo",
                detailImageName: "item_color_memo_detail",
                hint: "赤→青→黄→赤"
            ),
            .posterHint: Item(
                id: .posterHint,
                name: "ポスターのメモ",
                description: "「ポスターの裏を見よ」と書かれている。",
                imageName: "item_poster_hint",
                detailImageName: "item_poster_hint_detail",
                hint: "ポスターの裏"
            ),
            .candyRed: Item(
                id: .candyRed,
                name: "赤い飴",
                description: "イチゴ味の赤い飴。",
                imageName: "item_candy_red",
                detailImageName: nil,
                hint: nil
            ),
            .candyBlue: Item(
                id: .candyBlue,
                name: "青い飴",
                description: "ソーダ味の青い飴。",
                imageName: "item_candy_blue",
                detailImageName: nil,
                hint: nil
            ),
            .candyYellow: Item(
                id: .candyYellow,
                name: "黄色い飴",
                description: "レモン味の黄色い飴。",
                imageName: "item_candy_yellow",
                detailImageName: nil,
                hint: nil
            )
        ]
    }

    func item(for id: ItemID) -> Item? {
        items[id]
    }

    func allItems() -> [Item] {
        Array(items.values)
    }
}
