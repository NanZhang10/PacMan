import Foundation

enum MazeData {
    static let columns = 28
    static let rows = 31

    // Layout legend:
    //   '#' wall   '.' dot   'o' power pellet
    //   ' ' empty path   '-' ghost-house door
    // The middle horizontal corridor (row 14) is the warp tunnel.
    static let layout: [String] = [
        "############################", // 0
        "#............##............#", // 1
        "#.####.#####.##.#####.####.#", // 2
        "#o####.#####.##.#####.####o#", // 3
        "#.####.#####.##.#####.####.#", // 4
        "#..........................#", // 5
        "#.####.##.########.##.####.#", // 6
        "#.####.##.########.##.####.#", // 7
        "#......##....##....##......#", // 8
        "######.##### ## #####.######", // 9
        "######.##### ## #####.######", // 10
        "######.##          ##.######", // 11
        "######.## ###--### ##.######", // 12
        "######.## #      # ##.######", // 13
        "      .   #      #   .      ", // 14  <- tunnel row
        "######.## #      # ##.######", // 15
        "######.## ######## ##.######", // 16
        "######.##          ##.######", // 17
        "######.## ######## ##.######", // 18
        "######.## ######## ##.######", // 19
        "#............##............#", // 20
        "#.####.#####.##.#####.####.#", // 21
        "#.####.#####.##.#####.####.#", // 22
        "#o..##................##..o#", // 23
        "###.##.##.########.##.##.###", // 24
        "###.##.##.########.##.##.###", // 25
        "#......##....##....##......#", // 26
        "#.##########.##.##########.#", // 27
        "#.##########.##.##########.#", // 28
        "#..........................#", // 29
        "############################"  // 30
    ]

    static let pacmanStart = GridPoint(col: 13, row: 23)

    static let ghostHouseCenter = GridPoint(col: 13, row: 14)
    static let ghostHouseExit = GridPoint(col: 13, row: 11)

    // Spawn ghosts just above the ghost house to avoid the house-exit AI for MVP.
    static let blinkyStart = GridPoint(col: 13, row: 11)
    static let pinkyStart  = GridPoint(col: 14, row: 11)
    static let inkyStart   = GridPoint(col: 12, row: 11)
    static let clydeStart  = GridPoint(col: 15, row: 11)

    // Scatter targets (corners) for classic AI behavior.
    static let blinkyScatter = GridPoint(col: 25, row: 0)
    static let pinkyScatter  = GridPoint(col: 2,  row: 0)
    static let inkyScatter   = GridPoint(col: 27, row: 30)
    static let clydeScatter  = GridPoint(col: 0,  row: 30)

    static func parse() -> [[Tile]] {
        layout.map { row -> [Tile] in
            var tiles: [Tile] = []
            tiles.reserveCapacity(columns)
            for ch in row {
                tiles.append(Tile(rawValue: ch) ?? .empty)
            }
            // Pad short lines with empty tiles (defensive).
            while tiles.count < columns { tiles.append(.empty) }
            return tiles
        }
    }
}
