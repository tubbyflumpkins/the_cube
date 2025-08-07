# The Cube - Project Context for Claude

## Project Overview
**Name**: The Cube  
**Type**: iOS Multiplayer Voxel Game  
**Platform**: iOS 15.0+ (SceneKit/Swift)  
**Status**: Project structure created, Xcode project needs fixing

## Original Requirements
- iOS app with a giant 3D cube made of smaller cubes (voxel-based)
- User can break smaller cubes by touching them
- Cube has many layers, currently 20x20x20 for performance (scalable to larger sizes)
- Goal is to get to the center by breaking all cubes
- Multiplayer support - server that anyone can join
- Players can see other cubes being broken in real-time
- Every layer has different color/sound effect for breaking cubes
- Camera is moveable by dragging, pinching to zoom in/out

## Technical Architecture Decisions

### Frontend (iOS)
- **Framework**: SceneKit for 3D rendering (native iOS performance)
- **Language**: Swift with SwiftUI for UI
- **Voxel Engine**: Single-mesh rendering - only visible faces rendered as one geometry
- **Rendering**: Dynamic mesh regeneration on block break (huge performance gain)
- **Audio**: AVFoundation setup (currently disabled for simplicity)
- **Networking**: Socket.IO client for real-time multiplayer

### Backend (Server)
- **Runtime**: Node.js with Express
- **WebSocket**: Socket.IO for real-time communication
- **State Management**: In-memory game state tracking broken blocks
- **API**: REST endpoints for stats and health checks

## Current Project Structure
```
the_cube/
├── TheCube/                    # iOS App Source
│   ├── App/
│   │   ├── TheCubeApp.swift   # Main app entry point
│   │   └── ContentView.swift  # Main UI view with game scene
│   ├── Game/
│   │   ├── GameController.swift    # Main game logic controller
│   │   ├── AudioManager.swift      # Sound effects manager
│   │   └── VoxelEngine/
│   │       └── VoxelEngine.swift   # Voxel rendering and management
│   ├── Networking/
│   │   └── NetworkManager.swift    # Multiplayer client (Socket.IO)
│   └── Info.plist                  # iOS app configuration
├── Server/                     # Node.js Backend
│   ├── package.json           # Node dependencies
│   └── server.js              # WebSocket server implementation
├── TheCube.xcodeproj/         # Xcode project (NEEDS FIXING)
├── Package.swift              # Swift Package Manager config
└── README.md                  # User documentation
```

## What Has Been Completed

### ✅ iOS App Code
1. **TheCubeApp.swift**: SwiftUI app entry point
2. **ContentView.swift**: Main game view with HUD overlay showing layer/blocks remaining
3. **GameController.swift**: Core game logic including:
   - Scene setup with camera and lighting
   - Touch handling for block breaking
   - Camera controls (pan/zoom)
   - Particle effects
   - Network integration hooks
4. **VoxelEngine.swift**: Voxel management system with:
   - VoxelPosition struct for 3D coordinates
   - VoxelNode class for SceneKit integration
   - Octree-based storage for efficient memory usage
   - Layer-based color generation
   - Block breaking with inner layer revelation
5. **AudioManager.swift**: Procedural sound generation with frequency based on layer depth
6. **NetworkManager.swift**: Socket.IO client implementation (currently stubbed, needs package)

### ✅ Server Code
1. **server.js**: Complete WebSocket server with:
   - Player session management
   - Game state synchronization
   - Block breaking broadcasts
   - REST API endpoints (/stats, /health)
   - Milestone notifications every 1000 blocks

### ⚠️ Issues to Fix
1. **Xcode Project File**: The `.pbxproj` file is malformed and won't open
   - Error: `-[XCBuildConfiguration group]: unrecognized selector`
   - Need to regenerate using proper tooling

## Next Steps to Complete

### Immediate Priority
1. **Fix Xcode Project**: Use `xcodegen` or create minimal working project
2. **Add Dependencies**: Install Socket.IO-Client-Swift package
3. **Test Basic Functionality**: Ensure single-player mode works
4. **Enable Multiplayer**: Uncomment NetworkManager code after adding Socket.IO

### Configuration Needed
- Set development team in Xcode for code signing
- Configure bundle identifier
- Add app icons and launch screen

### To Run the Project
```bash
# Server
cd Server
npm install
npm start  # Runs on port 3000

# iOS (after fixing Xcode project)
open TheCube.xcodeproj
# Add Socket.IO package: https://github.com/socketio/socket.io-client-swift
# Build and run (Cmd+R)
```

## Key Implementation Details

### Voxel Optimization Strategy
- Single mesh for entire cube (not individual nodes per voxel)
- Only render visible faces (faces touching air)
- Dynamic mesh regeneration when blocks break
- Flush surfaces with no visible grid lines

### Multiplayer Protocol
- Binary protocol for efficiency
- Delta compression (only send changes)
- Client-side prediction with server reconciliation
- State sync on join for new players

### Performance Targets
- 60 FPS on iPhone 12+
- < 100ms network latency
- Support 100+ concurrent players
- Memory usage < 500MB

## Known Limitations
- Initial cube size (1000x1000x1000) may need reduction for older devices
- Network code requires Socket.IO package installation
- No persistence - game resets when server restarts

## Commands for Development
```bash
# Lint/format Swift code (if SwiftLint installed)
swiftlint autocorrect --path TheCube/

# Run server with auto-restart
cd Server && npx nodemon server.js

# Generate Xcode project (if using xcodegen)
xcodegen generate
```

## Testing Checklist
- [ ] Single cube breaks on tap
- [ ] Camera rotates with drag gesture
- [ ] Camera zooms with pinch gesture
- [ ] Different colors per layer
- [ ] Sound effects play on break
- [ ] Particle effects appear
- [ ] Server accepts connections
- [ ] Multiple clients can connect
- [ ] Block breaks sync between clients
- [ ] Performance stays above 30 FPS

## Troubleshooting

### If Xcode project won't open:
1. Delete TheCube.xcodeproj
2. Use xcodegen with provided spec
3. Or create new project in Xcode and add files

### If Socket.IO won't compile:
1. File → Add Package Dependencies
2. Enter: https://github.com/socketio/socket.io-client-swift
3. Add to TheCube target
4. Clean build folder (Cmd+Shift+K)

### If server won't start:
1. Check Node.js version (14+)
2. Run `npm install` in Server directory
3. Check port 3000 is not in use