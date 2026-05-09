import SpriteKit

final class Maze: SKNode {
    static let tileSize: CGFloat = 16

    private(set) var tiles: [[Tile]]
    private var dotNodes: [GridPoint: SKShapeNode] = [:]
    private(set) var totalDots: Int = 0

    let columns: Int
    let rows: Int

    override init() {
        self.tiles = MazeData.parse()
        self.columns = MazeData.columns
        self.rows = MazeData.rows
        super.init()
        buildWalls()
        buildDots()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not implemented") }

    // MARK: - Coordinate conversion

    func position(for grid: GridPoint) -> CGPoint {
        let x = (CGFloat(grid.col) + 0.5) * Maze.tileSize
        // Flip Y so row 0 is at the top of the maze in scene space.
        let y = CGFloat(rows - grid.row - 1) * Maze.tileSize + Maze.tileSize * 0.5
        return CGPoint(x: x, y: y)
    }

    func gridPoint(at position: CGPoint) -> GridPoint {
        let col = Int(floor(position.x / Maze.tileSize))
        let row = rows - 1 - Int(floor(position.y / Maze.tileSize))
        return GridPoint(col: col, row: row)
    }

    func tile(at grid: GridPoint) -> Tile {
        let wrapped = wrap(grid)
        guard wrapped.row >= 0, wrapped.row < rows,
              wrapped.col >= 0, wrapped.col < columns else { return .wall }
        return tiles[wrapped.row][wrapped.col]
    }

    func isWalkable(_ grid: GridPoint, allowDoor: Bool = false) -> Bool {
        let t = tile(at: grid)
        if t == .door { return allowDoor }
        return t.isWalkable
    }

    /// Wrap horizontally for the tunnel row.
    func wrap(_ grid: GridPoint) -> GridPoint {
        var g = grid
        if g.col < 0 { g.col = columns - 1 }
        if g.col >= columns { g.col = 0 }
        return g
    }

    // MARK: - Dots

    func consumeDot(at grid: GridPoint) -> Tile? {
        let wrapped = wrap(grid)
        let t = tiles[wrapped.row][wrapped.col]
        guard t == .dot || t == .pellet else { return nil }
        tiles[wrapped.row][wrapped.col] = .empty
        if let node = dotNodes.removeValue(forKey: wrapped) {
            node.removeFromParent()
        }
        return t
    }

    var remainingDots: Int { dotNodes.count }

    // MARK: - Build visuals

    private func buildWalls() {
        let wallColor = SKColor(red: 0.13, green: 0.20, blue: 0.85, alpha: 1.0)
        for r in 0..<rows {
            for c in 0..<columns {
                if tiles[r][c] == .wall {
                    let node = SKShapeNode(rectOf: CGSize(width: Maze.tileSize, height: Maze.tileSize))
                    node.fillColor = wallColor
                    node.strokeColor = wallColor
                    node.position = position(for: GridPoint(col: c, row: r))
                    node.zPosition = 0
                    addChild(node)
                } else if tiles[r][c] == .door {
                    let node = SKShapeNode(rectOf: CGSize(width: Maze.tileSize, height: 3))
                    node.fillColor = SKColor(red: 1.0, green: 0.7, blue: 0.85, alpha: 1.0)
                    node.strokeColor = .clear
                    node.position = position(for: GridPoint(col: c, row: r))
                    node.zPosition = 0
                    addChild(node)
                }
            }
        }
    }

    private func buildDots() {
        for r in 0..<rows {
            for c in 0..<columns {
                let g = GridPoint(col: c, row: r)
                let t = tiles[r][c]
                if t == .dot {
                    let node = SKShapeNode(circleOfRadius: 1.6)
                    node.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.6, alpha: 1.0)
                    node.strokeColor = .clear
                    node.position = position(for: g)
                    node.zPosition = 1
                    addChild(node)
                    dotNodes[g] = node
                    totalDots += 1
                } else if t == .pellet {
                    let node = SKShapeNode(circleOfRadius: 4)
                    node.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.6, alpha: 1.0)
                    node.strokeColor = .clear
                    node.position = position(for: g)
                    node.zPosition = 1
                    let pulse = SKAction.sequence([
                        SKAction.fadeAlpha(to: 0.3, duration: 0.25),
                        SKAction.fadeAlpha(to: 1.0, duration: 0.25)
                    ])
                    node.run(SKAction.repeatForever(pulse))
                    addChild(node)
                    dotNodes[g] = node
                    totalDots += 1
                }
            }
        }
    }

    var pixelSize: CGSize {
        CGSize(width: CGFloat(columns) * Maze.tileSize,
               height: CGFloat(rows) * Maze.tileSize)
    }
}
