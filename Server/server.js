const express = require('express');
const http = require('http');
const socketIO = require('socket.io');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

const server = http.createServer(app);
const io = socketIO(server, {
    cors: {
        origin: "*",
        methods: ["GET", "POST"]
    }
});

const PORT = process.env.PORT || 3000;

class GameState {
    constructor() {
        this.brokenBlocks = new Set();
        this.players = new Map();
        this.cubeSize = 20;
    }

    addPlayer(socketId, playerInfo) {
        this.players.set(socketId, {
            id: socketId,
            joinedAt: new Date(),
            blocksBreoken: 0,
            ...playerInfo
        });
    }

    removePlayer(socketId) {
        this.players.delete(socketId);
    }

    breakBlock(position) {
        const key = `${position.x}_${position.y}_${position.z}`;
        if (!this.brokenBlocks.has(key)) {
            this.brokenBlocks.add(key);
            return true;
        }
        return false;
    }

    getBrokenBlocks() {
        return Array.from(this.brokenBlocks).map(key => {
            const [x, y, z] = key.split('_').map(Number);
            return { x, y, z };
        });
    }

    getPlayerCount() {
        return this.players.size;
    }

    getStats() {
        return {
            totalPlayers: this.players.size,
            blocksBreoken: this.brokenBlocks.size,
            totalBlocks: this.calculateTotalBlocks(),
            progress: (this.brokenBlocks.size / this.calculateTotalBlocks()) * 100
        };
    }

    calculateTotalBlocks() {
        const n = this.cubeSize;
        return n * n * n - (n - 2) * (n - 2) * (n - 2);
    }
}

const gameState = new GameState();

io.on('connection', (socket) => {
    console.log(`Player connected: ${socket.id}`);
    
    gameState.addPlayer(socket.id, {
        ip: socket.handshake.address
    });

    socket.emit('syncState', gameState.getBrokenBlocks());

    socket.broadcast.emit('playerJoined', {
        playerId: socket.id,
        playerCount: gameState.getPlayerCount()
    });

    socket.on('breakBlock', (position) => {
        if (gameState.breakBlock(position)) {
            io.emit('blockBroken', position);
            
            const player = gameState.players.get(socket.id);
            if (player) {
                player.blocksBreoken++;
            }

            if (gameState.brokenBlocks.size % 1000 === 0) {
                io.emit('milestone', {
                    blocksBreaken: gameState.brokenBlocks.size,
                    stats: gameState.getStats()
                });
            }
        }
    });

    socket.on('requestSync', () => {
        socket.emit('syncState', gameState.getBrokenBlocks());
    });

    socket.on('disconnect', () => {
        console.log(`Player disconnected: ${socket.id}`);
        gameState.removePlayer(socket.id);
        
        socket.broadcast.emit('playerLeft', {
            playerId: socket.id,
            playerCount: gameState.getPlayerCount()
        });
    });
});

app.get('/stats', (req, res) => {
    res.json(gameState.getStats());
});

app.get('/health', (req, res) => {
    res.json({ status: 'healthy', uptime: process.uptime() });
});

server.listen(PORT, () => {
    console.log(`The Cube server running on port ${PORT}`);
    console.log(`WebSocket endpoint: ws://localhost:${PORT}`);
});