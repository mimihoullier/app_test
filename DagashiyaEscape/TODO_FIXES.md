# 駄菓子屋脱出ゲーム - 修正事項

## 現在の問題点

### 1. オブジェクトの形状がおかしい
**ファイル**: `Scenes/EntranceScene.swift`, `Scenes/ShopInsideScene.swift`

**問題**:
- 各インタラクティブオブジェクト（扉、ポスター、レジ、飴瓶など）が単純な色付き四角形で表示されている
- 昭和の駄菓子屋らしい見た目になっていない

**修正方針**:
- 各オブジェクトに適切なテクスチャ/画像を設定する
- または、SpriteKitのシェイプノードを使ってより適切な形状を作成する
- 背景画像を追加して雰囲気を出す

### 2. 部屋の遷移が動作しない
**ファイル**: `Views/GameContainerView.swift`, `Core/GameEngine/GameState.swift`

**問題**:
- 店内への入り口や入り口への戻りをタップしてもシーンが切り替わらない

**調査ポイント**:
- `ShopEnterNode`と`ExitToEntranceNode`の`onTap`が正しく呼ばれているか
- `InteractionResult.changeScene`が`GameState.processResult`で正しく処理されているか
- `GameContainerView`の`onChange(of: gameState.currentScene)`が発火しているか
- SpriteKitのタッチイベントがSwiftUIと競合していないか

**修正方針**:
- `BaseGameScene`の`handleTap`メソッドでデバッグログを追加して原因特定
- タップ検出のヒットテストを確認
- シーン切り替えのロジックを確認

## 修正の優先順位

1. **高**: 部屋の遷移を修正（ゲームが進行できない）
2. **中**: オブジェクトの見た目を改善
3. **低**: 背景画像やアセットの追加

## デバッグ手順

1. Xcodeでプロジェクトを開く:
   ```bash
   open DagashiyaEscape/DagashiyaEscape.xcodeproj
   ```

2. `BaseGameScene.swift`の`handleTap`メソッドにprint文を追加してタップが検出されているか確認

3. `GameState.swift`の`processResult`メソッドでシーン変更が呼ばれているか確認

4. シミュレータでテスト実行

## 関連ファイル

- `Core/SceneManagement/BaseGameScene.swift` - タップハンドリング
- `Core/GameEngine/GameState.swift` - 状態管理
- `Views/GameContainerView.swift` - シーン切り替えUI
- `Scenes/EntranceScene.swift` - 入り口シーン
- `Scenes/ShopInsideScene.swift` - 店内シーン
