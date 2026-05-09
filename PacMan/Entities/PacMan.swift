import SpriteKit

final class PacMan: Entity {
    private let body: SKShapeNode
    private var mouthOpen: CGFloat = 0.4 // 0 closed, 1 wide

    override init(maze: Maze, startTile: GridPoint) {
        let radius: CGFloat = Maze.tileSize * 0.45
        body = SKShapeNode()
        body.fillColor = SKColor(red: 1.0, green: 0.93, blue: 0.10, alpha: 1.0)
        body.strokeColor = .clear
        super.init(maze: maze, startTile: startTile)
        addChild(body)
        zPosition = 10
        moveSpeed = 75
        redrawMouth(radius: radius)
        animateMouth(radius: radius)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not implemented") }

    func setQueuedDirection(_ d: Direction) {
        nextDirection = d
        // Allow instant reversal even mid-tile.
        if d != .none, d == direction.opposite {
            reverseInPlace()
            updateRotation()
        }
    }

    override func chooseDirectionAtTile() {
        guard let maze = maze else { return }
        if nextDirection != .none {
            let target = currentTile + nextDirection.vector
            if maze.isWalkable(maze.wrap(target)) {
                direction = nextDirection
                nextDirection = .none
                updateRotation()
                return
            }
        }
        // If next tile in current direction is a wall, stop.
        if direction != .none {
            let ahead = maze.wrap(currentTile + direction.vector)
            if !maze.isWalkable(ahead) {
                direction = .none
            } else {
                updateRotation()
            }
        }
    }

    private func updateRotation() {
        zRotation = direction.angle
    }

    func reset(at grid: GridPoint) {
        teleport(to: grid)
        direction = .none
        nextDirection = .none
        zRotation = 0
    }

    private func redrawMouth(radius: CGFloat) {
        let path = CGMutablePath()
        let half = mouthOpen * .pi / 4 // mouth half-angle
        path.move(to: .zero)
        path.addArc(center: .zero,
                    radius: radius,
                    startAngle: half,
                    endAngle: 2 * .pi - half,
                    clockwise: false)
        path.closeSubpath()
        body.path = path
    }

    private func animateMouth(radius: CGFloat) {
        let action = SKAction.customAction(withDuration: 0.4) { [weak self] _, t in
            guard let self = self else { return }
            // 0 -> 1 -> 0
            let phase = sin(.pi * t / 0.4)
            self.mouthOpen = max(0.05, phase)
            self.redrawMouth(radius: radius)
        }
        run(SKAction.repeatForever(action))
    }
}
