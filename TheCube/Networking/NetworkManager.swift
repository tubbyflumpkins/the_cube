import Foundation
// NOTE: Add SocketIO package in Xcode:
// File > Add Package Dependencies > https://github.com/socketio/socket.io-client-swift
// import SocketIO

protocol NetworkManagerDelegate: AnyObject {
    func didConnect()
    func didDisconnect()
    func didReceiveBlockBreak(position: VoxelPosition)
}

// Stub implementation - uncomment and update after adding SocketIO package
class NetworkManager {
    weak var delegate: NetworkManagerDelegate?
    // private var manager: SocketManager?
    // private var socket: SocketIOClient?
    private let serverURL: String
    
    init(url: String) {
        self.serverURL = url
        setupSocket()
    }
    
    private func setupSocket() {
        // Uncomment after adding SocketIO package:
        /*
        guard let url = URL(string: serverURL) else { return }
        
        manager = SocketManager(socketURL: url, config: [
            .log(false),
            .compress,
            .reconnects(true),
            .reconnectAttempts(5),
            .reconnectWait(3)
        ])
        
        socket = manager?.defaultSocket
        
        socket?.on(clientEvent: .connect) { [weak self] data, ack in
            print("Connected to server")
            self?.delegate?.didConnect()
        }
        
        socket?.on(clientEvent: .disconnect) { [weak self] data, ack in
            print("Disconnected from server")
            self?.delegate?.didDisconnect()
        }
        
        socket?.on("blockBroken") { [weak self] data, ack in
            guard let dict = data.first as? [String: Any],
                  let x = dict["x"] as? Int,
                  let y = dict["y"] as? Int,
                  let z = dict["z"] as? Int else { return }
            
            let position = VoxelPosition(x: x, y: y, z: z)
            self?.delegate?.didReceiveBlockBreak(position: position)
        }
        
        socket?.on("playerJoined") { data, ack in
            if let playerInfo = data.first as? [String: Any] {
                print("Player joined: \(playerInfo)")
            }
        }
        
        socket?.on("playerLeft") { data, ack in
            if let playerInfo = data.first as? [String: Any] {
                print("Player left: \(playerInfo)")
            }
        }
        
        socket?.on("syncState") { [weak self] data, ack in
            if let state = data.first as? [[String: Any]] {
                self?.handleStateSync(state)
            }
        }
        */
    }
    
    func connect() {
        // socket?.connect()
        print("NetworkManager: Socket connection disabled - add SocketIO package first")
    }
    
    func disconnect() {
        // socket?.disconnect()
    }
    
    func sendBlockBreak(position: VoxelPosition) {
        /*
        let data: [String: Any] = [
            "x": position.x,
            "y": position.y,
            "z": position.z
        ]
        socket?.emit("breakBlock", data)
        */
    }
    
    private func handleStateSync(_ state: [[String: Any]]) {
        for blockData in state {
            guard let x = blockData["x"] as? Int,
                  let y = blockData["y"] as? Int,
                  let z = blockData["z"] as? Int else { continue }
            
            let position = VoxelPosition(x: x, y: y, z: z)
            delegate?.didReceiveBlockBreak(position: position)
        }
    }
}