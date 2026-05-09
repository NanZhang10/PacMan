import Foundation

enum Tile: Character {
    case wall = "#"
    case dot = "."
    case pellet = "o"
    case empty = " "
    case door = "-"

    var isWalkable: Bool {
        self != .wall
    }
}

struct GridPoint: Hashable {
    var col: Int
    var row: Int

    static let zero = GridPoint(col: 0, row: 0)

    static func + (lhs: GridPoint, rhs: GridPoint) -> GridPoint {
        GridPoint(col: lhs.col + rhs.col, row: lhs.row + rhs.row)
    }

    func distanceSquared(to other: GridPoint) -> Int {
        let dc = col - other.col
        let dr = row - other.row
        return dc * dc + dr * dr
    }
}

enum Direction: CaseIterable {
    case up, down, left, right, none

    var vector: GridPoint {
        switch self {
        case .up: return GridPoint(col: 0, row: -1)
        case .down: return GridPoint(col: 0, row: 1)
        case .left: return GridPoint(col: -1, row: 0)
        case .right: return GridPoint(col: 1, row: 0)
        case .none: return .zero
        }
    }

    var opposite: Direction {
        switch self {
        case .up: return .down
        case .down: return .up
        case .left: return .right
        case .right: return .left
        case .none: return .none
        }
    }

    var angle: CGFloat {
        switch self {
        case .right: return 0
        case .up: return .pi / 2
        case .left: return .pi
        case .down: return -.pi / 2
        case .none: return 0
        }
    }

    static var movement: [Direction] { [.up, .left, .down, .right] }
}
