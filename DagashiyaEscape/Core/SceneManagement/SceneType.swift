import Foundation

/// ゲームシーンの種類
enum SceneType: String, Codable {
    case entrance = "entrance"      // 入り口
    case shopInside = "shop_inside" // 店内

    /// シーンの表示名
    var displayName: String {
        switch self {
        case .entrance:
            return "駄菓子屋・入り口"
        case .shopInside:
            return "駄菓子屋・店内"
        }
    }

    /// 背景画像名
    var backgroundImageName: String {
        switch self {
        case .entrance:
            return "bg_entrance"
        case .shopInside:
            return "bg_shop_inside"
        }
    }
}
