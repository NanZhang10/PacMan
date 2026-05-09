import SpriteKit

enum GhostKind {
    case blinky, pinky, inky, clyde

    var color: SKColor {
        switch self {
        case .blinky: return SKColor(red: 1.0, green: 0.20, blue: 0.20, alpha: 1)
        case .pinky:  return SKColor(red: 1.0, green: 0.60, blue: 0.85, alpha: 1)
        case .inky:   return SKColor(red: 0.30, green: 0.85, blue: 1.0, alpha: 1)
        case .clyde:  return SKColor(red: 1.0, green: 0.65, blue: 0.20, alpha: 1)
        }
    }

    var scatterTarget: GridPoint {
        switch self {
        case .blinky: return MazeData.blinkyScatter
        case .pinky:  return MazeData.pinkyScatter
        case .inky:   return MazeData.inkyScatter
        case .clyde:  return MazeData.clydeScatter
        }
    }

    var startTile: GridPoint {
        switch self {
        case .blinky: return MazeData.blinkyStart
        case .pinky:  return MazeData.pinkyStart
        case .inky:   return MazeData.inkyStart
        case .clyde:  return MazeData.clydeStart
        }
    }
}

enum GhostState {
    case chase
    case scatter
    case frightened
    case eaten     // returning to house
}

final class Ghost: Entity {
    let kind: GhostKind
    private let body: SKShapeNode
    private let leftEye: SKShapeNode
    private let rightEye: SKShapeNode
    private(set) var state: GhostState = .scatter

    private let normalSpeed: CGFloat = 70
    private let frightenedSpeed: CGFloat = 40
    private let eatenSpeed: CGFloat = 130

    init(kind: GhostKind, maze: Maze) {
        self.kind = kind

        let radius: CGFloat = Maze.tileSize * 0.45
        body = SKShapeNode(circleOfRadius: radius)
        body.fillColor = kind.color
        body.strokeColor = .clear

        leftEye = SKShapeNode(circleOfRadius: 1.6)
        leftEye.fillColor = .white
        leftEye.strokeColor = .clear
        leftEye.position = CGPoint(x: -3, y: 2)

        rightEye = SKShapeNode(circleOfRadius: 1.6)
        rightEye.fillColor = .white
        rightEye.strokeColor = .clear
        rightEye.position = CGPoint(x: 3, y: 2)

        super.init(maze: maze, startTile: kind.startTile)
        addChild(body)
        addChild(leftEye)
        addChild(rightEye)
        zPosition = 9
        moveSpeed = normalSpeed
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not implemented") }

    /// Ghosts may pass through the ghost-house door only when in the .eaten state.
    override func canEnter(_ grid: GridPoint) -> Bool {
        guard let maze = maze else { return false }
        let allowDoor = (state == .eaten)
        return maze.isWalkable(grid, allowDoor: allowDoor)
    }

    func setState(_ newState: GhostState) {
        state = newState
        switch newState {
        case .chase, .scatter:
            moveSpeed = normalSpeed
            body.fillColor = kind.color
            body.alpha = 1
            leftEye.isHidden = false
            rightEye.isHidden = false
        case .frightened:
            moveSpeed = frightenedSpeed
            body.fillColor = SKColor(red: 0.10, green: 0.10, blue: 0.85, alpha: 1)
            body.alpha = 1
            leftEye.isHidden = false
            rightEye.isHidden = false
        case .eaten:
            moveSpeed = eatenSpeed
            body.fillColor = .clear
            body.alpha = 0.0
            leftEye.isHidden = false
            rightEye.isHidden = false
        }
    }

    func reset() {
        teleport(to: kind.startTile)
        direction = .left
        nextDirection = .none
        setState(.scatter)
    }

    /// Choose a direction at the current tile based on AI target.
    override func chooseDirectionAtTile() {
        guard let maze = maze else { return }

        let target = currentTarget()

        // Candidate directions: not reverse, must be walkable.
        var best: (dir: Direction, dist: Int)?
        for d in Direction.movement {
            if d == direction.opposite { continue }
            let next = maze.wrap(currentTile + d.vector)
            // Don't allow upward at certain "no-up" zones for classic AI fairness?
            // Skipped for MVP simplicity.
            guard canEnter(next) else { continue }
            let dist = next.distanceSquared(to: target)
            if best == nil || dist < best!.dist {
                best = (d, dist)
            }
        }

        if let chosen = best {
            direction = chosen.dir
        } else {
            // Dead end: reverse.
            direction = direction.opposite
        }

        // If eaten and we reach our start tile, recover.
        if state == .eaten && currentTile == kind.startTile {
            setState(.chase)
        }
    }

    private func currentTarget() -> GridPoint {
        switch state {
        case .scatter:
            return kind.scatterTarget
        case .eaten:
            return kind.startTile
        case .frightened:
            // Pseudo-random walk: pick a random target near current tile.
            let dx = Int.random(in: -3...3)
            let dy = Int.random(in: -3...3)
            return GridPoint(col: currentTile.col + dx, row: currentTile.row + dy)
        case .chase:
            return chaseTarget()
        }
    }

    var chaseTargetProvider: (() -> GridPoint)?

    private func chaseTarget() -> GridPoint {
        chaseTargetProvider?() ?? kind.scatterTarget
    }
}
