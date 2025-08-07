import SwiftUI
import SceneKit

struct ContentView: View {
    @StateObject private var gameController = GameController()
    
    var body: some View {
        ZStack {
            GameSceneView(gameController: gameController)
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    Text("Active Layer: \(gameController.currentLayer)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(10)
                    
                    Spacer()
                    
                    Text("Blocks: \(gameController.blocksRemaining)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(10)
                }
                .padding()
                
                Spacer()
            }
        }
        .statusBar(hidden: true)
    }
}

struct GameSceneView: UIViewRepresentable {
    let gameController: GameController
    
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = gameController.scene
        scnView.allowsCameraControl = false
        scnView.backgroundColor = UIColor.black
        scnView.antialiasingMode = .multisampling2X
        
        let tapGesture = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        scnView.addGestureRecognizer(tapGesture)
        
        let panGesture = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
        scnView.addGestureRecognizer(panGesture)
        
        let pinchGesture = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePinch(_:)))
        scnView.addGestureRecognizer(pinchGesture)
        
        return scnView
    }
    
    func updateUIView(_ uiView: SCNView, context: Context) {
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(gameController: gameController)
    }
    
    class Coordinator: NSObject {
        let gameController: GameController
        
        init(gameController: GameController) {
            self.gameController = gameController
        }
        
        @objc func handleTap(_ gestureRecognizer: UITapGestureRecognizer) {
            guard let scnView = gestureRecognizer.view as? SCNView else { return }
            let location = gestureRecognizer.location(in: scnView)
            gameController.handleTap(at: location, in: scnView)
        }
        
        @objc func handlePan(_ gestureRecognizer: UIPanGestureRecognizer) {
            let translation = gestureRecognizer.translation(in: gestureRecognizer.view)
            gameController.handlePan(translation: translation)
            gestureRecognizer.setTranslation(.zero, in: gestureRecognizer.view)
        }
        
        @objc func handlePinch(_ gestureRecognizer: UIPinchGestureRecognizer) {
            gameController.handlePinch(scale: gestureRecognizer.scale)
            gestureRecognizer.scale = 1.0
        }
    }
}

#Preview {
    ContentView()
}