import SwiftUI
import SceneKit
import Combine

class GameController: ObservableObject {
    @Published var currentLayer: Int = 1
    @Published var blocksRemaining: Int = 0
    @Published var isConnected: Bool = false
    
    let scene: SCNScene
    private let cameraNode: SCNNode
    private let cubeContainer: SCNNode
    private var voxelEngine: VoxelEngine
    private var networkManager: NetworkManager?
    
    private var cameraDistance: Float = 50
    private var cameraRotation = CGPoint(x: 45, y: 45)
    
    init() {
        scene = SCNScene()
        scene.background.contents = UIColor(red: 0.05, green: 0.05, blue: 0.1, alpha: 1.0)
        
        cameraNode = SCNNode()
        let camera = SCNCamera()
        camera.zFar = 10000
        camera.fieldOfView = 60
        cameraNode.camera = camera
        scene.rootNode.addChildNode(cameraNode)
        
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light!.type = .omni
        lightNode.position = SCNVector3(x: 0, y: 1000, z: 1000)
        scene.rootNode.addChildNode(lightNode)
        
        let ambientLightNode = SCNNode()
        ambientLightNode.light = SCNLight()
        ambientLightNode.light!.type = .ambient
        ambientLightNode.light!.color = UIColor(white: 0.3, alpha: 1.0)
        scene.rootNode.addChildNode(ambientLightNode)
        
        cubeContainer = SCNNode()
        scene.rootNode.addChildNode(cubeContainer)
        
        voxelEngine = VoxelEngine(cubeSize: 20)
        
        setupInitialCube()
        updateCamera()
    }
    
    private func setupInitialCube() {
        let cubeNode = voxelEngine.createCubeNode()
        cubeContainer.addChildNode(cubeNode)
        blocksRemaining = voxelEngine.totalBlocks
        currentLayer = voxelEngine.getCurrentActiveLayer()
    }
    
    func connectToServer(url: String) {
        networkManager = NetworkManager(url: url)
        networkManager?.delegate = self
        networkManager?.connect()
    }
    
    func handleTap(at location: CGPoint, in view: SCNView) {
        // Use more precise hit testing options
        let hitOptions: [SCNHitTestOption: Any] = [
            .boundingBoxOnly: false,
            .firstFoundOnly: false,
            .ignoreChildNodes: false,
            .backFaceCulling: true
        ]
        
        let hitResults = view.hitTest(location, options: hitOptions)
        
        // Try to find a hit on the cube mesh
        for hit in hitResults {
            // Get the hit point and normal to determine which face was hit
            let hitPoint = hit.worldCoordinates
            let hitNormal = hit.worldNormal
            
            // Calculate the voxel position based on hit point and normal direction
            if let voxelPos = voxelEngine.getVoxelFromHit(point: hitPoint, normal: hitNormal) {
                breakBlock(at: voxelPos)
                break
            }
        }
    }
    
    private func breakBlock(at position: VoxelPosition) {
        let blockLayer = voxelEngine.getLayer(for: position)
        let activeLayer = voxelEngine.getCurrentActiveLayer()
        
        guard voxelEngine.breakBlock(at: position) else { 
            if blockLayer != activeLayer {
                print("Cannot break block at \(position) - it's on layer \(blockLayer), but only layer \(activeLayer) is active")
            } else {
                print("Cannot break block at \(position)")
            }
            return 
        }
        
        blocksRemaining = voxelEngine.blocksRemaining
        currentLayer = voxelEngine.getCurrentActiveLayer()
        
        print("Broke block at \(position), active layer: \(currentLayer), \(blocksRemaining) blocks remaining")
        
        networkManager?.sendBlockBreak(position: position)
    }
    
    func handlePan(translation: CGPoint) {
        cameraRotation.x += translation.x * 0.5
        cameraRotation.y = max(-89, min(89, cameraRotation.y - translation.y * 0.5))
        updateCamera()
    }
    
    func handlePinch(scale: CGFloat) {
        cameraDistance = max(20, min(100, cameraDistance / Float(scale)))
        updateCamera()
    }
    
    private func updateCamera() {
        let radX = cameraRotation.x * .pi / 180
        let radY = cameraRotation.y * .pi / 180
        
        let x = cameraDistance * cos(Float(radY)) * sin(Float(radX))
        let y = cameraDistance * sin(Float(radY))
        let z = cameraDistance * cos(Float(radY)) * cos(Float(radX))
        
        cameraNode.position = SCNVector3(x: x, y: y, z: z)
        cameraNode.look(at: SCNVector3(0, 0, 0), up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 0, -1))
    }
}

extension GameController: NetworkManagerDelegate {
    func didConnect() {
        isConnected = true
    }
    
    func didDisconnect() {
        isConnected = false
    }
    
    func didReceiveBlockBreak(position: VoxelPosition) {
        DispatchQueue.main.async {
            self.breakBlock(at: position)
        }
    }
}