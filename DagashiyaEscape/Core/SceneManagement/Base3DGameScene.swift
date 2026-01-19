import SceneKit

/// 3Dゲームシーンの基底クラス
class Base3DGameScene: SCNScene {

    // MARK: - Properties

    /// ゲーム状態への参照
    weak var gameState: GameState?

    /// インタラクティブオブジェクトのリスト
    var interactiveObjects: [Interactive3DNode] = []

    /// カメラノード
    var cameraNode: SCNNode!

    /// メインライトノード
    var mainLightNode: SCNNode!

    /// アンビエントライトノード
    var ambientLightNode: SCNNode!

    /// シーンタイプ
    var sceneType: SceneType {
        fatalError("Subclasses must override sceneType")
    }

    // MARK: - Initialization

    override init() {
        super.init()
        setupCamera()
        setupLighting()
        setupRoom()
        setupInteractiveObjects()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    /// カメラをセットアップ
    func setupCamera() {
        let camera = SCNCamera()
        camera.fieldOfView = 60
        camera.zNear = 0.1
        camera.zFar = 100

        cameraNode = SCNNode()
        cameraNode.camera = camera
        // 一人称視点：部屋の中央、目線の高さ
        cameraNode.position = SCNVector3(0, 1.6, 2)
        cameraNode.eulerAngles = SCNVector3(-0.1, 0, 0) // 少し下向き
        rootNode.addChildNode(cameraNode)
    }

    /// ライティングをセットアップ（昭和の暖かい雰囲気）
    func setupLighting() {
        // メインライト（暖色系の柔らかい光）
        let mainLight = SCNLight()
        mainLight.type = .omni
        mainLight.color = UIColor(red: 1.0, green: 0.95, blue: 0.8, alpha: 1.0) // 暖色
        mainLight.intensity = 800
        mainLight.attenuationStartDistance = 5
        mainLight.attenuationEndDistance = 15

        mainLightNode = SCNNode()
        mainLightNode.light = mainLight
        mainLightNode.position = SCNVector3(0, 2.5, 0)
        rootNode.addChildNode(mainLightNode)

        // アンビエントライト
        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor(red: 0.4, green: 0.35, blue: 0.3, alpha: 1.0)
        ambientLight.intensity = 400

        ambientLightNode = SCNNode()
        ambientLightNode.light = ambientLight
        rootNode.addChildNode(ambientLightNode)
    }

    /// 部屋をセットアップ（サブクラスでオーバーライド）
    func setupRoom() {
        // サブクラスで実装
    }

    /// インタラクティブオブジェクトをセットアップ（サブクラスでオーバーライド）
    func setupInteractiveObjects() {
        // サブクラスで実装
    }

    // MARK: - Hit Testing

    /// タップを処理
    func handleTap(at location: CGPoint, in scnView: SCNView) {
        guard let gameState = gameState else { return }

        // ヒットテスト
        let hitResults = scnView.hitTest(location, options: [
            .searchMode: SCNHitTestSearchMode.closest.rawValue,
            .ignoreHiddenNodes: true
        ])

        for result in hitResults {
            // タップされたノードまたはその親からInteractive3DNodeを探す
            if let interactiveNode = findInteractiveNode(from: result.node) {
                if interactiveNode.isEnabled {
                    let interactionResult: InteractionResult

                    // 選択中のアイテムがあれば使用を試みる
                    if let selectedItem = gameState.selectedItem {
                        interactionResult = interactiveNode.onUseItem(selectedItem, with: gameState)
                    } else {
                        interactionResult = interactiveNode.onTap(with: gameState)
                    }

                    gameState.processResult(interactionResult)
                    return
                }
            }
        }

        // 何もない場所をタップした場合、選択をクリア
        gameState.selectItem(nil)
    }

    /// ノード階層からInteractive3DNodeを探す
    private func findInteractiveNode(from node: SCNNode) -> Interactive3DNode? {
        var currentNode: SCNNode? = node
        while let n = currentNode {
            if let interactive = n as? Interactive3DNode {
                return interactive
            }
            currentNode = n.parent
        }
        return nil
    }

    // MARK: - Helper Methods

    /// インタラクティブノードを追加
    func addInteractiveNode(_ node: Interactive3DNode) {
        rootNode.addChildNode(node)
        interactiveObjects.append(node)
    }

    /// インタラクティブノードを削除
    func removeInteractiveNode(withID objectID: String) {
        if let index = interactiveObjects.firstIndex(where: { $0.objectID == objectID }) {
            let node = interactiveObjects.remove(at: index)
            node.removeFromParentNode()
        }
    }

    /// オブジェクトを取得
    func getInteractiveNode(withID objectID: String) -> Interactive3DNode? {
        return interactiveObjects.first { $0.objectID == objectID }
    }

    // MARK: - Scene Refresh

    /// シーンを更新（状態変更後に呼ぶ）
    func refreshScene() {
        // サブクラスでオーバーライドして状態に応じた表示更新を行う
    }
}
