import SceneKit
import UIKit

/// 3D部屋・オブジェクト構築ヘルパー
struct Room3DBuilder {

    // MARK: - Colors (昭和駄菓子屋の色合い)

    /// 木目の茶色
    static let woodBrown = UIColor(red: 0.45, green: 0.3, blue: 0.2, alpha: 1.0)

    /// 暗めの木目
    static let darkWood = UIColor(red: 0.3, green: 0.2, blue: 0.12, alpha: 1.0)

    /// クリーム色の壁
    static let creamWall = UIColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)

    /// 赤いのれん
    static let norenRed = UIColor(red: 0.7, green: 0.15, blue: 0.1, alpha: 1.0)

    /// 金属色
    static let metalGray = UIColor(red: 0.5, green: 0.5, blue: 0.52, alpha: 1.0)

    /// 古い金属色
    static let oldMetal = UIColor(red: 0.4, green: 0.35, blue: 0.3, alpha: 1.0)

    // MARK: - Room Building

    /// 基本的な部屋を作成（床、壁、天井）
    static func buildRoom(width: CGFloat, height: CGFloat, depth: CGFloat) -> SCNNode {
        let roomNode = SCNNode()

        // 床
        let floor = buildFloor(width: width, depth: depth)
        floor.position = SCNVector3(0, 0, 0)
        roomNode.addChildNode(floor)

        // 天井
        let ceiling = buildCeiling(width: width, depth: depth)
        ceiling.position = SCNVector3(0, height, 0)
        roomNode.addChildNode(ceiling)

        // 壁（4方向）
        // 後ろの壁
        let backWall = buildWall(width: width, height: height)
        backWall.position = SCNVector3(0, height / 2, -depth / 2)
        roomNode.addChildNode(backWall)

        // 前の壁（カメラ側、見えないがあった方が自然）
        let frontWall = buildWall(width: width, height: height)
        frontWall.position = SCNVector3(0, height / 2, depth / 2)
        frontWall.eulerAngles = SCNVector3(0, Float.pi, 0)
        frontWall.opacity = 0 // 見えないようにする
        roomNode.addChildNode(frontWall)

        // 左の壁
        let leftWall = buildWall(width: depth, height: height)
        leftWall.position = SCNVector3(-width / 2, height / 2, 0)
        leftWall.eulerAngles = SCNVector3(0, Float.pi / 2, 0)
        roomNode.addChildNode(leftWall)

        // 右の壁
        let rightWall = buildWall(width: depth, height: height)
        rightWall.position = SCNVector3(width / 2, height / 2, 0)
        rightWall.eulerAngles = SCNVector3(0, -Float.pi / 2, 0)
        roomNode.addChildNode(rightWall)

        return roomNode
    }

    /// 床を作成
    static func buildFloor(width: CGFloat, depth: CGFloat) -> SCNNode {
        let floor = SCNFloor()
        floor.reflectivity = 0.1
        floor.firstMaterial?.diffuse.contents = woodBrown
        floor.firstMaterial?.specular.contents = UIColor.white.withAlphaComponent(0.3)

        let floorNode = SCNNode(geometry: floor)
        return floorNode
    }

    /// 天井を作成
    static func buildCeiling(width: CGFloat, depth: CGFloat) -> SCNNode {
        let ceiling = SCNPlane(width: width, height: depth)
        ceiling.firstMaterial?.diffuse.contents = creamWall
        ceiling.firstMaterial?.isDoubleSided = true

        let ceilingNode = SCNNode(geometry: ceiling)
        ceilingNode.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)
        return ceilingNode
    }

    /// 壁を作成
    static func buildWall(width: CGFloat, height: CGFloat) -> SCNNode {
        let wall = SCNPlane(width: width, height: height)
        wall.firstMaterial?.diffuse.contents = creamWall
        wall.firstMaterial?.isDoubleSided = true

        let wallNode = SCNNode(geometry: wall)
        return wallNode
    }

    // MARK: - Furniture Building

    /// 棚を作成
    static func buildShelf(width: CGFloat, height: CGFloat, depth: CGFloat) -> SCNNode {
        let shelfNode = SCNNode()

        // 棚板（複数段）
        let shelfCount = 3
        let spacing = height / CGFloat(shelfCount + 1)

        for i in 1...shelfCount {
            let board = SCNBox(width: width, height: 0.02, length: depth, chamferRadius: 0.005)
            board.firstMaterial?.diffuse.contents = darkWood

            let boardNode = SCNNode(geometry: board)
            boardNode.position = SCNVector3(0, spacing * CGFloat(i), 0)
            shelfNode.addChildNode(boardNode)
        }

        // 側板（左右）
        let sideBoard = SCNBox(width: 0.02, height: height, length: depth, chamferRadius: 0.005)
        sideBoard.firstMaterial?.diffuse.contents = darkWood

        let leftSide = SCNNode(geometry: sideBoard)
        leftSide.position = SCNVector3(-width / 2, height / 2, 0)
        shelfNode.addChildNode(leftSide)

        let rightSide = SCNNode(geometry: sideBoard)
        rightSide.position = SCNVector3(width / 2, height / 2, 0)
        shelfNode.addChildNode(rightSide)

        // 背板
        let backBoard = SCNBox(width: width, height: height, length: 0.01, chamferRadius: 0)
        backBoard.firstMaterial?.diffuse.contents = darkWood

        let back = SCNNode(geometry: backBoard)
        back.position = SCNVector3(0, height / 2, -depth / 2)
        shelfNode.addChildNode(back)

        return shelfNode
    }

    /// カウンターを作成
    static func buildCounter(width: CGFloat, height: CGFloat, depth: CGFloat) -> SCNNode {
        let counterNode = SCNNode()

        // 天板
        let top = SCNBox(width: width, height: 0.03, length: depth, chamferRadius: 0.01)
        top.firstMaterial?.diffuse.contents = woodBrown

        let topNode = SCNNode(geometry: top)
        topNode.position = SCNVector3(0, height, 0)
        counterNode.addChildNode(topNode)

        // 前面パネル
        let front = SCNBox(width: width, height: height, length: 0.02, chamferRadius: 0)
        front.firstMaterial?.diffuse.contents = darkWood

        let frontNode = SCNNode(geometry: front)
        frontNode.position = SCNVector3(0, height / 2, depth / 2)
        counterNode.addChildNode(frontNode)

        return counterNode
    }

    /// ドアを作成
    static func buildDoor(width: CGFloat, height: CGFloat, color: UIColor = .brown) -> SCNNode {
        let doorNode = SCNNode()

        // ドアパネル
        let panel = SCNBox(width: width, height: height, length: 0.05, chamferRadius: 0.01)
        panel.firstMaterial?.diffuse.contents = color

        let panelNode = SCNNode(geometry: panel)
        panelNode.position = SCNVector3(0, height / 2, 0)
        doorNode.addChildNode(panelNode)

        // ドアノブ
        let knob = SCNCylinder(radius: 0.03, height: 0.05)
        knob.firstMaterial?.diffuse.contents = metalGray
        knob.firstMaterial?.metalness.contents = 0.8

        let knobNode = SCNNode(geometry: knob)
        knobNode.position = SCNVector3(width / 2 - 0.1, height / 2, 0.05)
        knobNode.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)
        doorNode.addChildNode(knobNode)

        return doorNode
    }

    // MARK: - Object Building

    /// ポスターを作成
    static func buildPoster(width: CGFloat, height: CGFloat, color: UIColor) -> SCNNode {
        let poster = SCNPlane(width: width, height: height)
        poster.firstMaterial?.diffuse.contents = color
        poster.firstMaterial?.isDoubleSided = true

        let posterNode = SCNNode(geometry: poster)
        return posterNode
    }

    /// 金庫を作成
    static func buildSafe(size: CGFloat) -> SCNNode {
        let safeNode = SCNNode()

        // 本体
        let body = SCNBox(width: size, height: size, length: size * 0.8, chamferRadius: 0.02)
        body.firstMaterial?.diffuse.contents = metalGray
        body.firstMaterial?.metalness.contents = 0.6

        let bodyNode = SCNNode(geometry: body)
        safeNode.addChildNode(bodyNode)

        // ダイヤル
        let dial = SCNCylinder(radius: size * 0.15, height: 0.02)
        dial.firstMaterial?.diffuse.contents = UIColor.black

        let dialNode = SCNNode(geometry: dial)
        dialNode.position = SCNVector3(0, 0, size * 0.4 + 0.01)
        dialNode.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)
        safeNode.addChildNode(dialNode)

        return safeNode
    }

    /// レジスターを作成
    static func buildRegister() -> SCNNode {
        let registerNode = SCNNode()

        // 本体
        let body = SCNBox(width: 0.35, height: 0.25, length: 0.3, chamferRadius: 0.02)
        body.firstMaterial?.diffuse.contents = oldMetal
        body.firstMaterial?.metalness.contents = 0.7

        let bodyNode = SCNNode(geometry: body)
        bodyNode.position = SCNVector3(0, 0.125, 0)
        registerNode.addChildNode(bodyNode)

        // キー部分
        let keys = SCNBox(width: 0.2, height: 0.05, length: 0.15, chamferRadius: 0.01)
        keys.firstMaterial?.diffuse.contents = UIColor.darkGray

        let keysNode = SCNNode(geometry: keys)
        keysNode.position = SCNVector3(0, 0.275, 0.05)
        keysNode.eulerAngles = SCNVector3(-0.3, 0, 0)
        registerNode.addChildNode(keysNode)

        // 数字ディスプレイ
        let display = SCNBox(width: 0.15, height: 0.08, length: 0.02, chamferRadius: 0.005)
        display.firstMaterial?.diffuse.contents = UIColor.black
        display.firstMaterial?.emission.contents = UIColor(red: 0.2, green: 0.3, blue: 0.2, alpha: 1.0)

        let displayNode = SCNNode(geometry: display)
        displayNode.position = SCNVector3(0, 0.32, 0.14)
        displayNode.eulerAngles = SCNVector3(-0.2, 0, 0)
        registerNode.addChildNode(displayNode)

        return registerNode
    }

    /// 飴瓶を作成
    static func buildCandyJar(color: UIColor) -> SCNNode {
        let jarNode = SCNNode()

        // 瓶本体（透明なガラス）
        let jar = SCNCylinder(radius: 0.08, height: 0.2)
        jar.firstMaterial?.diffuse.contents = UIColor.white.withAlphaComponent(0.3)
        jar.firstMaterial?.transparency = 0.7
        jar.firstMaterial?.specular.contents = UIColor.white

        let jarBodyNode = SCNNode(geometry: jar)
        jarBodyNode.position = SCNVector3(0, 0.1, 0)
        jarNode.addChildNode(jarBodyNode)

        // 飴（色付きの球を複数配置）
        for _ in 0..<5 {
            let candy = SCNSphere(radius: 0.02)
            candy.firstMaterial?.diffuse.contents = color

            let candyNode = SCNNode(geometry: candy)
            let randomX = CGFloat.random(in: -0.04...0.04)
            let randomY = CGFloat.random(in: 0.05...0.15)
            let randomZ = CGFloat.random(in: -0.04...0.04)
            candyNode.position = SCNVector3(randomX, randomY, randomZ)
            jarNode.addChildNode(candyNode)
        }

        // 蓋
        let lid = SCNCylinder(radius: 0.09, height: 0.03)
        lid.firstMaterial?.diffuse.contents = woodBrown

        let lidNode = SCNNode(geometry: lid)
        lidNode.position = SCNVector3(0, 0.215, 0)
        jarNode.addChildNode(lidNode)

        return jarNode
    }

    /// ラジオを作成
    static func buildRadio() -> SCNNode {
        let radioNode = SCNNode()

        // 本体
        let body = SCNBox(width: 0.25, height: 0.15, length: 0.1, chamferRadius: 0.02)
        body.firstMaterial?.diffuse.contents = UIColor(red: 0.5, green: 0.35, blue: 0.2, alpha: 1.0)

        let bodyNode = SCNNode(geometry: body)
        bodyNode.position = SCNVector3(0, 0.075, 0)
        radioNode.addChildNode(bodyNode)

        // スピーカーグリル
        let grill = SCNCylinder(radius: 0.04, height: 0.01)
        grill.firstMaterial?.diffuse.contents = UIColor.darkGray

        let grillNode = SCNNode(geometry: grill)
        grillNode.position = SCNVector3(-0.06, 0.075, 0.05)
        grillNode.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)
        radioNode.addChildNode(grillNode)

        // ダイヤル
        let dial = SCNCylinder(radius: 0.025, height: 0.02)
        dial.firstMaterial?.diffuse.contents = oldMetal

        let dialNode = SCNNode(geometry: dial)
        dialNode.position = SCNVector3(0.06, 0.075, 0.05)
        dialNode.eulerAngles = SCNVector3(Float.pi / 2, 0, 0)
        radioNode.addChildNode(dialNode)

        return radioNode
    }

    /// 新聞を作成
    static func buildNewspaper() -> SCNNode {
        let newspaper = SCNBox(width: 0.3, height: 0.01, length: 0.4, chamferRadius: 0)
        newspaper.firstMaterial?.diffuse.contents = UIColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)

        let newspaperNode = SCNNode(geometry: newspaper)
        return newspaperNode
    }

    /// メモを作成
    static func buildMemo(color: UIColor = .white) -> SCNNode {
        let memo = SCNBox(width: 0.1, height: 0.005, length: 0.12, chamferRadius: 0)
        memo.firstMaterial?.diffuse.contents = color

        let memoNode = SCNNode(geometry: memo)
        return memoNode
    }

    /// のれんを作成
    static func buildNoren() -> SCNNode {
        let norenNode = SCNNode()

        // 横棒
        let bar = SCNCylinder(radius: 0.02, height: 1.0)
        bar.firstMaterial?.diffuse.contents = darkWood

        let barNode = SCNNode(geometry: bar)
        barNode.eulerAngles = SCNVector3(0, 0, Float.pi / 2)
        barNode.position = SCNVector3(0, 0, 0)
        norenNode.addChildNode(barNode)

        // 布（複数の短冊）
        let stripCount = 5
        let stripWidth: CGFloat = 0.15
        let stripHeight: CGFloat = 0.8
        let totalWidth = stripWidth * CGFloat(stripCount)

        for i in 0..<stripCount {
            let strip = SCNPlane(width: stripWidth, height: stripHeight)
            strip.firstMaterial?.diffuse.contents = norenRed
            strip.firstMaterial?.isDoubleSided = true

            let stripNode = SCNNode(geometry: strip)
            let xPos = -totalWidth / 2 + stripWidth / 2 + CGFloat(i) * stripWidth
            stripNode.position = SCNVector3(xPos, -stripHeight / 2, 0)
            norenNode.addChildNode(stripNode)
        }

        return norenNode
    }

    /// 看板を作成
    static func buildSignboard(text: String) -> SCNNode {
        let signNode = SCNNode()

        // 板
        let board = SCNBox(width: 0.6, height: 0.3, length: 0.03, chamferRadius: 0.01)
        board.firstMaterial?.diffuse.contents = woodBrown

        let boardNode = SCNNode(geometry: board)
        signNode.addChildNode(boardNode)

        // テキスト
        let textGeometry = SCNText(string: text, extrusionDepth: 0.01)
        textGeometry.font = UIFont.boldSystemFont(ofSize: 0.08)
        textGeometry.firstMaterial?.diffuse.contents = UIColor.white

        let textNode = SCNNode(geometry: textGeometry)
        // テキストを中央揃え
        let (min, max) = textGeometry.boundingBox
        let textWidth = max.x - min.x
        let textHeight = max.y - min.y
        textNode.position = SCNVector3(-CGFloat(textWidth) / 2, -CGFloat(textHeight) / 2, 0.02)
        signNode.addChildNode(textNode)

        return signNode
    }

    /// 矢印ナビゲーションUIを作成
    /// - Parameters:
    ///   - direction: 矢印の向き（"up", "down", "left", "right"）
    ///   - label: ラベルテキスト
    /// - Returns: 矢印ノード
    static func buildNavigationArrow(direction: String, label: String) -> SCNNode {
        let arrowNode = SCNNode()

        // 背景パネル（半透明の丸角四角形）
        let panelWidth: CGFloat = 0.8
        let panelHeight: CGFloat = 0.4
        let panel = SCNBox(width: panelWidth, height: panelHeight, length: 0.02, chamferRadius: 0.05)
        panel.firstMaterial?.diffuse.contents = UIColor.black.withAlphaComponent(0.6)

        let panelNode = SCNNode(geometry: panel)
        arrowNode.addChildNode(panelNode)

        // 矢印の三角形を作成
        let arrowPath = UIBezierPath()
        let arrowSize: CGFloat = 0.12

        switch direction {
        case "up":
            arrowPath.move(to: CGPoint(x: 0, y: arrowSize))
            arrowPath.addLine(to: CGPoint(x: -arrowSize * 0.7, y: -arrowSize * 0.3))
            arrowPath.addLine(to: CGPoint(x: arrowSize * 0.7, y: -arrowSize * 0.3))
            arrowPath.close()
        case "down":
            arrowPath.move(to: CGPoint(x: 0, y: -arrowSize))
            arrowPath.addLine(to: CGPoint(x: -arrowSize * 0.7, y: arrowSize * 0.3))
            arrowPath.addLine(to: CGPoint(x: arrowSize * 0.7, y: arrowSize * 0.3))
            arrowPath.close()
        case "left":
            arrowPath.move(to: CGPoint(x: -arrowSize, y: 0))
            arrowPath.addLine(to: CGPoint(x: arrowSize * 0.3, y: arrowSize * 0.7))
            arrowPath.addLine(to: CGPoint(x: arrowSize * 0.3, y: -arrowSize * 0.7))
            arrowPath.close()
        case "right":
            arrowPath.move(to: CGPoint(x: arrowSize, y: 0))
            arrowPath.addLine(to: CGPoint(x: -arrowSize * 0.3, y: arrowSize * 0.7))
            arrowPath.addLine(to: CGPoint(x: -arrowSize * 0.3, y: -arrowSize * 0.7))
            arrowPath.close()
        default:
            break
        }

        let arrowShape = SCNShape(path: arrowPath, extrusionDepth: 0.02)
        arrowShape.firstMaterial?.diffuse.contents = UIColor.white
        arrowShape.firstMaterial?.emission.contents = UIColor.white.withAlphaComponent(0.3)

        let arrowShapeNode = SCNNode(geometry: arrowShape)
        arrowShapeNode.position = SCNVector3(0, 0.08, 0.02)
        arrowNode.addChildNode(arrowShapeNode)

        // ラベルテキスト
        let textGeometry = SCNText(string: label, extrusionDepth: 0.005)
        textGeometry.font = UIFont.boldSystemFont(ofSize: 0.06)
        textGeometry.firstMaterial?.diffuse.contents = UIColor.white

        let textNode = SCNNode(geometry: textGeometry)
        let (min, max) = textGeometry.boundingBox
        let textWidth = max.x - min.x
        textNode.position = SCNVector3(-CGFloat(textWidth) / 2, -0.12, 0.02)
        arrowNode.addChildNode(textNode)

        return arrowNode
    }
}
