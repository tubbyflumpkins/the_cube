# The Cube - Collaborative Multiplayer iOS Game

A massive 3D voxel-breaking game where players collaborate to reach the center of a 1000x1000x1000 cube.

## Features

- **Massive Scale**: 1 billion potential voxels in a gigantic cube
- **Multiplayer**: Real-time collaboration with players worldwide
- **Progressive Layers**: Each layer has unique colors and sounds
- **Intuitive Controls**: Touch to break, drag to rotate, pinch to zoom
- **Optimized Rendering**: Advanced LOD and culling for smooth performance

## Project Structure

```
the_cube/
├── TheCube/                 # iOS App
│   ├── App/                # Main app files
│   ├── Game/               # Game logic
│   │   └── VoxelEngine/    # Voxel rendering system
│   └── Networking/         # Multiplayer client
├── Server/                 # Node.js multiplayer server
└── TheCube.xcodeproj      # Xcode project
```

## Setup Instructions

### iOS App

1. Open `TheCube.xcodeproj` in Xcode
2. Select your development team in project settings
3. Build and run on simulator or device (iOS 15.0+)

### Server

1. Navigate to Server directory:
   ```bash
   cd Server
   npm install
   ```

2. Start the server:
   ```bash
   npm start
   ```
   Server runs on `http://localhost:3000`

## How to Play

1. **Break Blocks**: Tap on any cube to break it
2. **Navigate**: 
   - Drag to rotate camera around the cube
   - Pinch to zoom in/out
3. **Progress**: Work through layers to reach the center
4. **Collaborate**: See other players' progress in real-time

## Technical Details

### iOS Technologies
- **SceneKit**: 3D rendering framework
- **Swift/SwiftUI**: Modern iOS development
- **Socket.IO**: Real-time multiplayer communication

### Optimizations
- **Octree Structure**: Efficient voxel storage
- **Instanced Rendering**: Batch rendering for performance
- **LOD System**: Level of detail based on distance
- **Delta Compression**: Efficient network updates

### Server Architecture
- **Node.js/Express**: Backend framework
- **Socket.IO**: WebSocket communication
- **Game State**: In-memory state management
- **REST API**: Stats and health endpoints

## API Endpoints

- `GET /stats` - Game statistics
- `GET /health` - Server health check
- WebSocket events:
  - `breakBlock` - Break a block
  - `blockBroken` - Block broken by player
  - `syncState` - Sync game state
  - `playerJoined/Left` - Player events

## Performance Targets

- 60 FPS on iPhone 12 and newer
- < 100ms network latency
- Support for 100+ concurrent players
- Efficient memory usage with LOD

## Future Enhancements

- Leaderboards and achievements
- Special power-ups and tools
- Seasonal events and challenges
- Cross-platform support (Android)
- Persistent world state