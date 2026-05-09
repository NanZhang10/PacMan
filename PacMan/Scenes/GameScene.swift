import SpriteKit

final class GameScene: SKScene {
    static let designSize = CGSize(width: 448, height: 576)
    private let mazeOriginY: CGFloat = 30   // leave space for HUD at top

    private var maze: Maze!
    private var pacman: PacMan!
    private var ghosts: [Ghost] = []
    private let hud = HUD()

    private var lastUpdate: TimeInterval = 0
    private var score = 0
    private var highScore = UserDefaults.standard.integer(forKey: "pm.highScore")
    private var lives = 3
    private var frightenedTimer: TimeInterval = 0
    private var ghostsEatenInPellet = 0
    private var isPausedGame = false
    private var startMessageNode: SKLabelNode?
    private var gameOverShown = false
    private var hasStarted = false

    override func didMove(to view: SKView) {
        backgroundColor = .black
        scaleMode = .aspectFit
        size = GameScene.designSize

        setupMaze()
        setupPacMan()
        setupGhosts()
        setupHUD()
        showStartMessage("SWIPE TO START")
    }

    private func setupMaze() {
        maze = Maze()
        maze.position = CGPoint(x: 0, y: mazeOriginY)
        addChild(maze)
    }

    private func setupPacMan() {
        pacman = PacMan(maze: maze, startTile: MazeData.pacmanStart)
        pacman.position = maze.position(for: MazeData.pacmanStart)
        maze.addChild(pacman)
    }

    private func setupGhosts() {
        for kind in [GhostKind.blinky, .pinky, .inky, .clyde] {
            let g = Ghost(kind: kind, maze: maze)
            g.position = maze.position(for: kind.startTile)
            g.direction = .left
            maze.addChild(g)
            ghosts.append(g)
        }
        // Wire chase targets.
        wireGhostAI()
    }

    private func setupHUD() {
        hud.position = CGPoint(x: 0, y: GameScene.designSize.height - 24)
        hud.layout(width: GameScene.designSize.width)
        hud.update(score: score, highScore: highScore, lives: lives)
        addChild(hud)
    }

    private func wireGhostAI() {
        for g in ghosts {
            switch g.kind {
            case .blinky:
                g.chaseTargetProvider = { [weak self] in
                    self?.pacman.currentTile ?? .zero
                }
            case .pinky:
                g.chaseTargetProvider = { [weak self] in
                    guard let self = self else { return .zero }
                    let p = self.pacman.currentTile
                    let v = self.pacman.direction.vector
                    return GridPoint(col: p.col + v.col * 4, row: p.row + v.row * 4)
                }
            case .inky:
                g.chaseTargetProvider = { [weak self] in
                    guard let self = self,
                          let blinky = self.ghosts.first(where: { $0.kind == .blinky }) else { return .zero }
                    let p = self.pacman.currentTile
                    let v = self.pacman.direction.vector
                    let pivot = GridPoint(col: p.col + v.col * 2, row: p.row + v.row * 2)
                    let bx = blinky.currentTile
                    return GridPoint(col: pivot.col + (pivot.col - bx.col),
                                     row: pivot.row + (pivot.row - bx.row))
                }
            case .clyde:
                g.chaseTargetProvider = { [weak self] in
                    guard let self = self else { return .zero }
                    let p = self.pacman.currentTile
                    let g_ = self.ghosts.first { $0.kind == .clyde }!
                    let dist = g_.currentTile.distanceSquared(to: p)
                    return dist > 64 ? p : GhostKind.clyde.scatterTarget
                }
            }
            g.setState(.chase)
        }
    }

    // MARK: - Input

    func didSwipe(_ direction: Direction) {
        if !hasStarted {
            hasStarted = true
            startMessageNode?.removeFromParent()
            startMessageNode = nil
        }
        if gameOverShown {
            restart()
            return
        }
        pacman.setQueuedDirection(direction)
    }

    // MARK: - Update

    override func update(_ currentTime: TimeInterval) {
        if lastUpdate == 0 { lastUpdate = currentTime }
        let dt = CGFloat(min(currentTime - lastUpdate, 1.0 / 30.0))
        lastUpdate = currentTime

        guard hasStarted, !isPausedGame, !gameOverShown else { return }

        pacman.update(deltaTime: dt)
        for g in ghosts { g.update(deltaTime: dt) }

        // Eat dots.
        if let eaten = maze.consumeDot(at: pacman.currentTile) {
            switch eaten {
            case .dot:
                score += 10
            case .pellet:
                score += 50
                enterFrightenedMode()
            default: break
            }
            updateHUD()
            if maze.remainingDots == 0 {
                levelComplete()
                return
            }
        }

        // Frightened countdown.
        if frightenedTimer > 0 {
            frightenedTimer -= TimeInterval(dt)
            if frightenedTimer <= 0 {
                exitFrightenedMode()
            }
        }

        // Ghost collisions.
        checkGhostCollisions()
    }

    private func enterFrightenedMode() {
        frightenedTimer = 7.0
        ghostsEatenInPellet = 0
        for g in ghosts where g.state != .eaten {
            g.setState(.frightened)
            g.direction = g.direction.opposite
        }
    }

    private func exitFrightenedMode() {
        frightenedTimer = 0
        for g in ghosts where g.state == .frightened {
            g.setState(.chase)
        }
    }

    private func checkGhostCollisions() {
        for g in ghosts {
            if g.currentTile == pacman.currentTile {
                switch g.state {
                case .chase, .scatter:
                    pacmanDied()
                    return
                case .frightened:
                    let bonus = 200 * Int(pow(2.0, Double(ghostsEatenInPellet)))
                    score += bonus
                    ghostsEatenInPellet += 1
                    g.setState(.eaten)
                    updateHUD()
                case .eaten:
                    break
                }
            }
        }
    }

    private func pacmanDied() {
        lives -= 1
        updateHUD()
        if lives <= 0 {
            gameOver()
        } else {
            resetPositions()
            hasStarted = false
            showStartMessage("SWIPE TO CONTINUE")
        }
    }

    private func resetPositions() {
        pacman.reset(at: MazeData.pacmanStart)
        for g in ghosts { g.reset() }
        wireGhostAI()
        frightenedTimer = 0
        ghostsEatenInPellet = 0
    }

    private func levelComplete() {
        // For MVP: restart the whole maze with same lives.
        maze.removeFromParent()
        maze = Maze()
        maze.position = CGPoint(x: 0, y: mazeOriginY)
        addChild(maze)
        pacman = PacMan(maze: maze, startTile: MazeData.pacmanStart)
        maze.addChild(pacman)
        ghosts.removeAll()
        setupGhosts()
        hasStarted = false
        showStartMessage("LEVEL UP — SWIPE")
    }

    private func gameOver() {
        gameOverShown = true
        if score > highScore {
            highScore = score
            UserDefaults.standard.set(highScore, forKey: "pm.highScore")
        }
        let label = SKLabelNode(fontNamed: "Menlo-Bold")
        label.text = "GAME OVER — TAP TO RESTART"
        label.fontSize = 18
        label.fontColor = .red
        label.position = CGPoint(x: size.width / 2, y: size.height / 2)
        label.name = "gameOver"
        addChild(label)
    }

    private func showStartMessage(_ text: String) {
        startMessageNode?.removeFromParent()
        let label = SKLabelNode(fontNamed: "Menlo-Bold")
        label.text = text
        label.fontSize = 16
        label.fontColor = .yellow
        label.position = CGPoint(x: size.width / 2, y: size.height / 2 - 40)
        addChild(label)
        startMessageNode = label
    }

    private func restart() {
        gameOverShown = false
        score = 0
        lives = 3
        if let go = childNode(withName: "gameOver") {
            go.removeFromParent()
        }
        maze.removeFromParent()
        maze = Maze()
        maze.position = CGPoint(x: 0, y: mazeOriginY)
        addChild(maze)
        pacman = PacMan(maze: maze, startTile: MazeData.pacmanStart)
        maze.addChild(pacman)
        ghosts.removeAll()
        setupGhosts()
        updateHUD()
        hasStarted = false
        showStartMessage("SWIPE TO START")
    }

    private func updateHUD() {
        hud.update(score: score, highScore: highScore, lives: lives)
    }

    // Tap to restart on game over.
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if gameOverShown { restart() }
    }
}
