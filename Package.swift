// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TheCube",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "TheCubeKit",
            targets: ["TheCubeKit"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/socketio/socket.io-client-swift", from: "16.0.0")
    ],
    targets: [
        .target(
            name: "TheCubeKit",
            dependencies: [
                .product(name: "SocketIO", package: "socket.io-client-swift")
            ],
            path: "TheCube",
            sources: [
                "App/TheCubeApp.swift",
                "App/ContentView.swift", 
                "Game/GameController.swift",
                "Game/VoxelEngine/VoxelEngine.swift",
                "Game/AudioManager.swift",
                "Networking/NetworkManager.swift"
            ]
        )
    ]
)