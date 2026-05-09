import UIKit

protocol InputDelegate: AnyObject {
    func didSwipe(_ direction: Direction)
}

final class InputController {
    weak var delegate: InputDelegate?
    private var targets: [SwipeTarget] = []

    func attach(to view: UIView) {
        let dirs: [(UISwipeGestureRecognizer.Direction, Direction)] = [
            (.up, .up), (.down, .down), (.left, .left), (.right, .right)
        ]
        for (uiDir, gameDir) in dirs {
            let target = SwipeTarget(direction: gameDir, owner: self)
            targets.append(target)
            let r = UISwipeGestureRecognizer(target: target, action: #selector(SwipeTarget.fire))
            r.direction = uiDir
            view.addGestureRecognizer(r)
        }
    }
}

final class SwipeTarget: NSObject {
    let direction: Direction
    weak var owner: InputController?

    init(direction: Direction, owner: InputController) {
        self.direction = direction
        self.owner = owner
    }

    @objc func fire() {
        owner?.delegate?.didSwipe(direction)
    }
}
