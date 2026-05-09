import UIKit
import SpriteKit

final class GameViewController: UIViewController {
    private let input = InputController()
    private weak var scene: GameScene?

    override func loadView() {
        let skView = SKView(frame: UIScreen.main.bounds)
        skView.ignoresSiblingOrder = true
        skView.backgroundColor = .black
        view = skView
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let scene = GameScene(size: GameScene.designSize)
        scene.scaleMode = .aspectFit
        self.scene = scene
        (view as? SKView)?.presentScene(scene)

        input.delegate = self
        input.attach(to: view)
    }

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
}

extension GameViewController: InputDelegate {
    func didSwipe(_ direction: Direction) {
        scene?.didSwipe(direction)
    }
}
