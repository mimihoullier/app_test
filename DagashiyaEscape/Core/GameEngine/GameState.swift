import Foundation
import Combine

/// ゲームの状態を管理するクラス
final class GameState: ObservableObject {
    static let shared = GameState()

    // MARK: - Published Properties

    /// 現在のシーン
    @Published var currentScene: SceneType = .entrance

    /// インベントリ（所持アイテム）
    @Published var inventory: [Item] = []

    /// 選択中のアイテム
    @Published var selectedItem: Item?

    /// 表示中のメッセージ
    @Published var currentMessage: String?

    /// 表示中のパズル
    @Published var currentPuzzle: PuzzleType?

    /// アイテム詳細表示
    @Published var showingItemDetail: Item?

    /// ゲームクリアフラグ
    @Published var isGameComplete: Bool = false

    // MARK: - Game Flags

    /// パズルの解決状態
    @Published var solvedPuzzles: Set<String> = []

    /// オブジェクトの状態（開いた/使用済みなど）
    @Published var objectStates: [String: Bool] = [:]

    // MARK: - Puzzle Specific States

    /// レジが開いているか
    var isRegisterOpen: Bool {
        get { objectStates["register_open"] ?? false }
        set { objectStates["register_open"] = newValue }
    }

    /// 飴瓶パズルが解決済みか
    var isCandyPuzzleSolved: Bool {
        get { solvedPuzzles.contains("candy_sequence") }
        set {
            if newValue {
                solvedPuzzles.insert("candy_sequence")
            } else {
                solvedPuzzles.remove("candy_sequence")
            }
        }
    }

    /// ポスターが移動済みか
    var isPosterMoved: Bool {
        get { objectStates["poster_moved"] ?? false }
        set { objectStates["poster_moved"] = newValue }
    }

    /// 金庫が開いているか
    var isSafeOpen: Bool {
        get { objectStates["safe_open"] ?? false }
        set { objectStates["safe_open"] = newValue }
    }

    /// ラジオパズルが解決済みか
    var isRadioPuzzleSolved: Bool {
        get { solvedPuzzles.contains("radio_frequency") }
        set {
            if newValue {
                solvedPuzzles.insert("radio_frequency")
            } else {
                solvedPuzzles.remove("radio_frequency")
            }
        }
    }

    // MARK: - Initialization

    private init() {}

    // MARK: - Inventory Management

    /// アイテムを追加
    func addItem(_ itemID: ItemID) {
        guard let item = ItemDatabase.shared.item(for: itemID) else { return }
        if !inventory.contains(item) {
            inventory.append(item)
        }
    }

    /// アイテムを削除
    func removeItem(_ itemID: ItemID) {
        inventory.removeAll { $0.id == itemID }
        if selectedItem?.id == itemID {
            selectedItem = nil
        }
    }

    /// アイテムを持っているか確認
    func hasItem(_ itemID: ItemID) -> Bool {
        inventory.contains { $0.id == itemID }
    }

    /// アイテムを選択
    func selectItem(_ item: Item?) {
        selectedItem = item
    }

    // MARK: - Scene Management

    /// シーンを変更
    func changeScene(to scene: SceneType) {
        currentScene = scene
    }

    // MARK: - Message Management

    /// メッセージを表示
    func showMessage(_ message: String) {
        currentMessage = message
    }

    /// メッセージを閉じる
    func dismissMessage() {
        currentMessage = nil
    }

    // MARK: - Puzzle Management

    /// パズルを表示
    func showPuzzle(_ puzzle: PuzzleType) {
        currentPuzzle = puzzle
    }

    /// パズルを閉じる
    func dismissPuzzle() {
        currentPuzzle = nil
    }

    // MARK: - Interaction Result Processing

    /// インタラクション結果を処理
    func processResult(_ result: InteractionResult) {
        switch result {
        case .message(let text):
            showMessage(text)

        case .acquireItem(let itemID):
            addItem(itemID)
            if let item = ItemDatabase.shared.item(for: itemID) {
                showMessage("「\(item.name)」を手に入れた！")
            }

        case .changeScene(let scene):
            changeScene(to: scene)

        case .showPuzzle(let puzzle):
            showPuzzle(puzzle)

        case .showItemDetail(let itemID):
            if let item = ItemDatabase.shared.item(for: itemID) {
                showingItemDetail = item
            }

        case .sequence(let results):
            for r in results {
                processResult(r)
            }

        case .gameComplete:
            isGameComplete = true

        case .none:
            break
        }
    }

    // MARK: - Reset

    /// ゲームをリセット
    func reset() {
        currentScene = .entrance
        inventory = []
        selectedItem = nil
        currentMessage = nil
        currentPuzzle = nil
        showingItemDetail = nil
        isGameComplete = false
        solvedPuzzles = []
        objectStates = [:]
    }
}
