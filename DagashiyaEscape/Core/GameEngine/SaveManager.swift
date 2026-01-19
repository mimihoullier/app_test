import Foundation

/// セーブデータの構造
struct SaveData: Codable {
    let currentScene: SceneType
    let inventoryItemIDs: [ItemID]
    let solvedPuzzles: Set<String>
    let objectStates: [String: Bool]
    let savedAt: Date
}

/// セーブ/ロード管理クラス
final class SaveManager {
    static let shared = SaveManager()

    private let saveKey = "dagashiya_escape_save"
    private let userDefaults = UserDefaults.standard

    private init() {}

    // MARK: - Save

    /// ゲーム状態をセーブ
    func save(gameState: GameState) -> Bool {
        let saveData = SaveData(
            currentScene: gameState.currentScene,
            inventoryItemIDs: gameState.inventory.map { $0.id },
            solvedPuzzles: gameState.solvedPuzzles,
            objectStates: gameState.objectStates,
            savedAt: Date()
        )

        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(saveData)
            userDefaults.set(data, forKey: saveKey)
            return true
        } catch {
            print("Save failed: \(error)")
            return false
        }
    }

    // MARK: - Load

    /// セーブデータをロード
    func load(into gameState: GameState) -> Bool {
        guard let data = userDefaults.data(forKey: saveKey) else {
            return false
        }

        do {
            let decoder = JSONDecoder()
            let saveData = try decoder.decode(SaveData.self, from: data)

            gameState.currentScene = saveData.currentScene
            gameState.inventory = saveData.inventoryItemIDs.compactMap {
                ItemDatabase.shared.item(for: $0)
            }
            gameState.solvedPuzzles = saveData.solvedPuzzles
            gameState.objectStates = saveData.objectStates
            gameState.selectedItem = nil
            gameState.currentMessage = nil
            gameState.currentPuzzle = nil
            gameState.showingItemDetail = nil
            gameState.isGameComplete = false

            return true
        } catch {
            print("Load failed: \(error)")
            return false
        }
    }

    // MARK: - Delete

    /// セーブデータを削除
    func deleteSave() {
        userDefaults.removeObject(forKey: saveKey)
    }

    // MARK: - Check

    /// セーブデータが存在するか
    func hasSaveData() -> Bool {
        return userDefaults.data(forKey: saveKey) != nil
    }

    /// セーブデータの日時を取得
    func getSaveDate() -> Date? {
        guard let data = userDefaults.data(forKey: saveKey) else {
            return nil
        }

        do {
            let decoder = JSONDecoder()
            let saveData = try decoder.decode(SaveData.self, from: data)
            return saveData.savedAt
        } catch {
            return nil
        }
    }
}
