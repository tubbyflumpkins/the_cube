import SceneKit

struct VoxelPosition: Hashable, Codable {
    let x: Int
    let y: Int
    let z: Int
    
    var nodeID: String {
        "voxel_\(x)_\(y)_\(z)"
    }
}

class VoxelEngine {
    let cubeSize: Int
    let maxLayers: Int
    private var filledVoxels: Set<VoxelPosition> = []
    private var meshNode: SCNNode?
    private var currentActiveLayer: Int
    
    var totalBlocks: Int {
        filledVoxels.count
    }
    
    var blocksRemaining: Int {
        filledVoxels.count
    }
    
    init(cubeSize: Int) {
        self.cubeSize = cubeSize
        self.maxLayers = cubeSize / 2
        self.currentActiveLayer = 1 // Start with outermost layer
        initializeVoxels()
    }
    
    private func initializeVoxels() {
        // Fill the entire cube initially
        for x in 0..<cubeSize {
            for y in 0..<cubeSize {
                for z in 0..<cubeSize {
                    filledVoxels.insert(VoxelPosition(x: x, y: y, z: z))
                }
            }
        }
    }
    
    func createCubeNode() -> SCNNode {
        let node = generateMeshNode()
        meshNode = node
        return node
    }
    
    private func generateMeshNode() -> SCNNode {
        var vertices: [SCNVector3] = []
        var normals: [SCNVector3] = []
        var colors: [SCNVector3] = []
        var indices: [Int32] = []
        
        // For each filled voxel, check which faces are visible
        for voxel in filledVoxels {
            // Check each face - only add if the adjacent voxel is empty
            let faces = [
                (offset: VoxelPosition(x: voxel.x + 1, y: voxel.y, z: voxel.z), normal: SCNVector3(1, 0, 0)),   // Right
                (offset: VoxelPosition(x: voxel.x - 1, y: voxel.y, z: voxel.z), normal: SCNVector3(-1, 0, 0)),  // Left
                (offset: VoxelPosition(x: voxel.x, y: voxel.y + 1, z: voxel.z), normal: SCNVector3(0, 1, 0)),   // Top
                (offset: VoxelPosition(x: voxel.x, y: voxel.y - 1, z: voxel.z), normal: SCNVector3(0, -1, 0)),  // Bottom
                (offset: VoxelPosition(x: voxel.x, y: voxel.y, z: voxel.z + 1), normal: SCNVector3(0, 0, 1)),   // Front
                (offset: VoxelPosition(x: voxel.x, y: voxel.y, z: voxel.z - 1), normal: SCNVector3(0, 0, -1))   // Back
            ]
            
            for (adjacentPos, normal) in faces {
                // Only add face if adjacent position is empty or out of bounds
                if !isInBounds(adjacentPos) || !filledVoxels.contains(adjacentPos) {
                    addFace(voxel: voxel, normal: normal, vertices: &vertices, normals: &normals, colors: &colors, indices: &indices)
                }
            }
        }
        
        // Create geometry from the collected data
        let vertexSource = SCNGeometrySource(vertices: vertices)
        let normalSource = SCNGeometrySource(normals: normals)
        let colorSource = SCNGeometrySource(data: Data(bytes: colors.flatMap { [$0.x, $0.y, $0.z] }, 
                                                       count: colors.count * 3 * MemoryLayout<Float>.size),
                                           semantic: .color,
                                           vectorCount: colors.count,
                                           usesFloatComponents: true,
                                           componentsPerVector: 3,
                                           bytesPerComponent: MemoryLayout<Float>.size,
                                           dataOffset: 0,
                                           dataStride: MemoryLayout<Float>.size * 3)
        
        let element = SCNGeometryElement(indices: indices, primitiveType: .triangles)
        
        let geometry = SCNGeometry(sources: [vertexSource, normalSource, colorSource], elements: [element])
        
        // Simple material
        let material = SCNMaterial()
        material.diffuse.contents = UIColor.white
        material.lightingModel = .lambert
        geometry.materials = [material]
        
        let node = SCNNode(geometry: geometry)
        return node
    }
    
    private func addFace(voxel: VoxelPosition, normal: SCNVector3, vertices: inout [SCNVector3], 
                        normals: inout [SCNVector3], colors: inout [SCNVector3], indices: inout [Int32]) {
        let baseIndex = Int32(vertices.count)
        let worldPos = voxelToWorld(voxel)
        let halfSize: Float = 0.5
        
        // Get color based on layer
        let layer = getLayer(for: voxel)
        let color = getLayerColor(for: layer)
        let colorVec = SCNVector3(color.x, color.y, color.z)
        
        // Add vertices based on which face we're creating
        if normal.x > 0 { // Right face
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y - halfSize, worldPos.z - halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y + halfSize, worldPos.z - halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y + halfSize, worldPos.z + halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y - halfSize, worldPos.z + halfSize))
        } else if normal.x < 0 { // Left face
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y - halfSize, worldPos.z + halfSize))
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y + halfSize, worldPos.z + halfSize))
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y + halfSize, worldPos.z - halfSize))
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y - halfSize, worldPos.z - halfSize))
        } else if normal.y > 0 { // Top face
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y + halfSize, worldPos.z + halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y + halfSize, worldPos.z + halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y + halfSize, worldPos.z - halfSize))
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y + halfSize, worldPos.z - halfSize))
        } else if normal.y < 0 { // Bottom face
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y - halfSize, worldPos.z - halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y - halfSize, worldPos.z - halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y - halfSize, worldPos.z + halfSize))
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y - halfSize, worldPos.z + halfSize))
        } else if normal.z > 0 { // Front face
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y - halfSize, worldPos.z + halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y - halfSize, worldPos.z + halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y + halfSize, worldPos.z + halfSize))
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y + halfSize, worldPos.z + halfSize))
        } else if normal.z < 0 { // Back face
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y - halfSize, worldPos.z - halfSize))
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y - halfSize, worldPos.z - halfSize))
            vertices.append(SCNVector3(worldPos.x - halfSize, worldPos.y + halfSize, worldPos.z - halfSize))
            vertices.append(SCNVector3(worldPos.x + halfSize, worldPos.y + halfSize, worldPos.z - halfSize))
        }
        
        // Add normals and colors
        for _ in 0..<4 {
            normals.append(normal)
            colors.append(colorVec)
        }
        
        // Add indices for two triangles
        indices.append(baseIndex)
        indices.append(baseIndex + 1)
        indices.append(baseIndex + 2)
        indices.append(baseIndex)
        indices.append(baseIndex + 2)
        indices.append(baseIndex + 3)
    }
    
    private func isInBounds(_ position: VoxelPosition) -> Bool {
        return position.x >= 0 && position.x < cubeSize &&
               position.y >= 0 && position.y < cubeSize &&
               position.z >= 0 && position.z < cubeSize
    }
    
    private func voxelToWorld(_ position: VoxelPosition) -> SCNVector3 {
        let offset = Float(cubeSize) / 2.0
        return SCNVector3(
            x: Float(position.x) - offset + 0.5,
            y: Float(position.y) - offset + 0.5,
            z: Float(position.z) - offset + 0.5
        )
    }
    
    func breakBlock(at position: VoxelPosition) -> Bool {
        guard filledVoxels.contains(position) else {
            return false
        }
        
        // Check if this block belongs to the current active layer
        let blockLayer = getLayer(for: position)
        if blockLayer != currentActiveLayer {
            return false // Can only break blocks from the current active layer
        }
        
        filledVoxels.remove(position)
        
        // Check if the current layer is complete
        if !hasBlocksInLayer(currentActiveLayer) {
            // Move to the next layer
            currentActiveLayer += 1
            print("Layer \(currentActiveLayer - 1) complete! Now breaking layer \(currentActiveLayer)")
        }
        
        // Regenerate the mesh
        if let parent = meshNode?.parent {
            meshNode?.removeFromParentNode()
            let newNode = generateMeshNode()
            parent.addChildNode(newNode)
            meshNode = newNode
        }
        
        return true
    }
    
    // Check if there are any blocks remaining in a specific layer
    private func hasBlocksInLayer(_ layer: Int) -> Bool {
        for voxel in filledVoxels {
            if getLayer(for: voxel) == layer {
                return true
            }
        }
        return false
    }
    
    // Get the current active layer (which layer can be broken)
    func getCurrentActiveLayer() -> Int {
        return currentActiveLayer
    }
    
    func getLayer(for position: VoxelPosition) -> Int {
        let distanceFromEdge = min(
            position.x, cubeSize - 1 - position.x,
            position.y, cubeSize - 1 - position.y,
            position.z, cubeSize - 1 - position.z
        )
        return distanceFromEdge + 1
    }
    
    func getCurrentLayer(for position: VoxelPosition) -> Int {
        return getLayer(for: position)
    }
    
    private func getLayerColor(for layer: Int) -> SCNVector3 {
        let hue = Float(layer) / Float(maxLayers)
        // Convert HSV to RGB
        let c: Float = 0.8 // saturation
        let x = c * (1 - abs(fmodf(hue * 6, 2) - 1))
        
        var r: Float = 0, g: Float = 0, b: Float = 0
        
        if hue < 1.0/6 {
            r = c; g = x; b = 0
        } else if hue < 2.0/6 {
            r = x; g = c; b = 0
        } else if hue < 3.0/6 {
            r = 0; g = c; b = x
        } else if hue < 4.0/6 {
            r = 0; g = x; b = c
        } else if hue < 5.0/6 {
            r = x; g = 0; b = c
        } else {
            r = c; g = 0; b = x
        }
        
        // Add brightness
        let brightness: Float = 0.9
        return SCNVector3(r * brightness, g * brightness, b * brightness)
    }
    
    // For hit testing, we need to convert world position back to voxel position
    func worldToVoxel(_ worldPos: SCNVector3) -> VoxelPosition? {
        let offset = Float(cubeSize) / 2.0
        let x = Int(round(worldPos.x + offset - 0.5))
        let y = Int(round(worldPos.y + offset - 0.5))
        let z = Int(round(worldPos.z + offset - 0.5))
        
        let pos = VoxelPosition(x: x, y: y, z: z)
        if isInBounds(pos) && filledVoxels.contains(pos) {
            return pos
        }
        return nil
    }
    
    // Improved hit detection using hit point and normal
    func getVoxelFromHit(point: SCNVector3, normal: SCNVector3) -> VoxelPosition? {
        // Move slightly back from the hit point along the normal to ensure we're inside the voxel
        let adjustedPoint = SCNVector3(
            x: point.x - normal.x * 0.1,
            y: point.y - normal.y * 0.1,
            z: point.z - normal.z * 0.1
        )
        
        let offset = Float(cubeSize) / 2.0
        
        // Convert to voxel coordinates
        let x = Int(floor(adjustedPoint.x + offset))
        let y = Int(floor(adjustedPoint.y + offset))
        let z = Int(floor(adjustedPoint.z + offset))
        
        let pos = VoxelPosition(x: x, y: y, z: z)
        
        // Verify this voxel exists
        if isInBounds(pos) && filledVoxels.contains(pos) {
            return pos
        }
        
        // If that didn't work, try the original point
        return worldToVoxel(point)
    }
}