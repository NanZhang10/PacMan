import SpriteKit

final class HUD: SKNode {
    private let scoreLabel = SKLabelNode(fontNamed: "Menlo-Bold")
    private let highLabel = SKLabelNode(fontNamed: "Menlo-Bold")
    private let livesNode = SKNode()

    override init() {
        super.init()
        scoreLabel.fontSize = 14
        scoreLabel.fontColor = .white
        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.text = "SCORE 0"
        addChild(scoreLabel)

        highLabel.fontSize = 14
        highLabel.fontColor = .yellow
        highLabel.horizontalAlignmentMode = .right
        highLabel.text = "HI 0"
        addChild(highLabel)

        addChild(livesNode)
        layout(width: 448)
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) not implemented") }

    func layout(width: CGFloat) {
        scoreLabel.position = CGPoint(x: 8, y: 0)
        highLabel.position = CGPoint(x: width - 8, y: 0)
        livesNode.position = CGPoint(x: 8, y: -24)
    }

    func update(score: Int, highScore: Int, lives: Int) {
        scoreLabel.text = "SCORE \(score)"
        highLabel.text = "HI \(max(score, highScore))"

        livesNode.removeAllChildren()
        for i in 0..<max(0, lives) {
            let icon = SKShapeNode(circleOfRadius: 6)
            icon.fillColor = SKColor(red: 1.0, green: 0.93, blue: 0.10, alpha: 1)
            icon.strokeColor = .clear
            icon.position = CGPoint(x: CGFloat(i) * 18, y: 0)
            livesNode.addChild(icon)
        }
    }
}
