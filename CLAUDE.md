# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Status

昭和駄菓子屋脱出ゲーム（DagashiyaEscape）を開発中。

## 作業再開時の手順

1. **まず修正事項を確認**: `DagashiyaEscape/TODO_FIXES.md` を読んで、現在の問題点と修正方針を確認する
2. 優先度の高い問題から順に修正する
3. 修正後は必ずシミュレータでテストする

## プロジェクト構成

```
DagashiyaEscape/
├── App/                    # アプリエントリポイント
├── Core/                   # コアロジック
│   ├── GameEngine/         # GameState, SaveManager
│   ├── SceneManagement/    # BaseGameScene, SceneType
│   ├── Inventory/          # Item, ItemDatabase
│   └── Interaction/        # InteractiveObject, InteractionResult
├── Scenes/                 # SpriteKitシーン（EntranceScene, ShopInsideScene）
├── Views/                  # SwiftUIビュー
└── Resources/              # Assets.xcassets
```

## ビルド・実行コマンド

```bash
# ビルド
xcodebuild -project DagashiyaEscape/DagashiyaEscape.xcodeproj -scheme DagashiyaEscape -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -configuration Debug build

# シミュレータ起動・実行
xcrun simctl boot "iPhone 17 Pro"
open -a Simulator
xcrun simctl install booted ~/Library/Developer/Xcode/DerivedData/DagashiyaEscape-*/Build/Products/Debug-iphonesimulator/DagashiyaEscape.app
xcrun simctl launch booted com.example.DagashiyaEscape
```

## 技術スタック

- SwiftUI + SpriteKit ハイブリッド
- iOS 16.0+
- Swift
