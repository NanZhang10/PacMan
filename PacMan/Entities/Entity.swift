import SpriteKit

/// Tile-locked entity movement.
///
/// At any given time the entity is moving from `currentTile` toward `targetTile`,
/// or stopped (currentTile == targetTile, direction = .none).
/// At each tile arrival, `chooseDirectionAtTile()` decides the next move; if the
/// chosen direction is blocked the entity stops cleanly at the tile center.
class Entity: SKNode {
    weak var maze: Maze?

    var direction: Direction = .none
    var nextDirection: Direction = .none
    var moveSpeed: CGFloat = 80   // points per second

    private(set) var currentTile: GridPoint = .zero
    fileprivate(set) var targetTile: GridPoint = .zero

    /// Reverse direction mid-tile by swapping the from/to tiles.
    func reverseInPlace() {
        let oldCurrent = currentTile
        currentTile = targetTile
        targetTile = oldCurrent
        direction = direction.opposite
    }

    init(maze: Maze, startTile: GridPoint) {
        self.maze = maze
        super.init()
        teleport(to: startTile)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not implemented") }

    func teleport(to grid: GridPoint) {
        guard let maze = maze else { return }
        currentTile = grid
        targetTile = grid
        position = maze.position(for: grid)
    }

    /// Subclasses override to allow special tiles (ghost-house door for ghosts).
    func canEnter(_ grid: GridPoint) -> Bool {
        guard let maze = maze else { return false }
        return maze.isWalkable(grid)
    }

    /// Subclasses override to update queued direction (player) or AI choice (ghost).
    func chooseDirectionAtTile() {}

    func update(deltaTime: CGFloat) {
        guard let maze = maze else { return }
        var remaining = moveSpeed * deltaTime

        while remaining > 0 {
            // If we have no target (i.e. just arrived), pick one.
            if currentTile == targetTile {
                chooseDirectionAtTile()
                if direction == .none { return }
                let candidate = currentTile + direction.vector
                let wrapped = maze.wrap(candidate)
                if !canEnter(wrapped) {
                    direction = .none
                    return
                }
                targetTile = wrapped
            }

            // Compute distance remaining to target tile center.
            let target = maze.position(for: targetTile)
            let dx = target.x - position.x
            let dy = target.y - position.y
            let dist = hypot(dx, dy)

            // Tunnel wrap: if the target is on the opposite side of the maze
            // (e.g. we moved left from col 0 to col 27), do not interpolate
            // across the entire screen — teleport.
            let pixelWidth = CGFloat(maze.columns) * Maze.tileSize
            if dist > pixelWidth / 2 {
                position = target
                currentTile = targetTile
                continue
            }

            if dist <= remaining {
                position = target
                currentTile = targetTile
                remaining -= dist
                // Loop continues to pick a new target.
            } else if dist > 0 {
                position.x += remaining * dx / dist
                position.y += remaining * dy / dist
                remaining = 0
            } else {
                remaining = 0
            }
        }
    }
}
