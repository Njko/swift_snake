import SwiftUI
import Observation

// MARK: - Supporting Types

struct Point: Equatable, Hashable {
    var x: Int
    var y: Int
}

enum Direction {
    case up, down, left, right

    var dx: Int {
        switch self {
        case .left:  return -1
        case .right: return  1
        default:     return  0
        }
    }

    var dy: Int {
        switch self {
        case .up:    return -1
        case .down:  return  1
        default:     return  0
        }
    }

    /// Returns true if this direction is directly opposite to `other`.
    func isOpposite(to other: Direction) -> Bool {
        switch (self, other) {
        case (.up, .down), (.down, .up),
             (.left, .right), (.right, .left):
            return true
        default:
            return false
        }
    }
}

enum GameState {
    case start, playing, gameover
}

enum Difficulty: String, CaseIterable, Identifiable {
    case facile    = "Facile"
    case normal    = "Normal"
    case difficile = "Difficile"
    case expert    = "Expert"

    var id: String { rawValue }

    /// Initial tick interval in seconds.
    var base: TimeInterval {
        switch self {
        case .facile:    return 0.280
        case .normal:    return 0.200
        case .difficile: return 0.120
        case .expert:    return 0.065
        }
    }

    /// Minimum tick interval in seconds.
    var minInterval: TimeInterval {
        switch self {
        case .facile:    return 0.160
        case .normal:    return 0.110
        case .difficile: return 0.065
        case .expert:    return 0.040
        }
    }

    /// Decrease per acceleration step in seconds.
    var decrease: TimeInterval {
        switch self {
        case .facile:    return 0.004
        case .normal:    return 0.005
        case .difficile: return 0.006
        case .expert:    return 0.003
        }
    }

    var label: String { rawValue }
}

// MARK: - GameModel

@MainActor
@Observable
class GameModel {

    // MARK: Constants
    static let gridSize = 20

    // MARK: Game State
    var state: GameState        = .start
    var snake: [Point]          = []
    var food: Point             = Point(x: 0, y: 0)
    var direction: Direction    = .right
    var score: Int              = 0
    var isNewRecord: Bool       = false
    var difficulty: Difficulty  = .normal

    // MARK: Persistent high score
    @ObservationIgnored
    private var _highScore: Int = UserDefaults.standard.integer(forKey: "highScore")
    var highScore: Int {
        get { _highScore }
        set {
            _highScore = newValue
            UserDefaults.standard.set(newValue, forKey: "highScore")
        }
    }

    // MARK: Private state
    @ObservationIgnored private var nextDir: Direction = .right
    @ObservationIgnored private var currentInterval: TimeInterval = 0.200
    @ObservationIgnored private var foodEaten: Int = 0
    @ObservationIgnored private var timer: Timer?

    // MARK: - Public API

    func startGame() {
        let mid = Self.gridSize / 2
        snake = [
            Point(x: mid,     y: mid),
            Point(x: mid - 1, y: mid),
            Point(x: mid - 2, y: mid)
        ]
        direction       = .right
        nextDir         = .right
        score           = 0
        foodEaten       = 0
        isNewRecord     = false
        currentInterval = difficulty.base
        placeFood()
        state = .playing
        scheduleTimer()
    }

    func endGame() {
        timer?.invalidate()
        timer = nil
        if score > highScore {
            highScore   = score
            isNewRecord = true
        }
        state = .gameover
    }

    /// Called by the gesture recogniser to request a direction change.
    func requestDirection(_ newDir: Direction) {
        guard state == .playing else { return }
        // Anti-retournement : on compare par rapport à nextDir (pas direction)
        // pour bloquer deux inputs rapides consécutifs contradictoires.
        if !newDir.isOpposite(to: nextDir) {
            nextDir = newDir
        }
    }

    // MARK: - Private Helpers

    private func scheduleTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(
            withTimeInterval: currentInterval,
            repeats: false
        ) { [weak self] _ in
            // Timer callbacks fire on the RunLoop thread that scheduled the timer.
            // Because GameModel is @MainActor and we always call scheduleTimer()
            // from @MainActor context, the timer is added to the main RunLoop and
            // this closure executes on the main thread. The MainActor.assumeIsolated
            // call makes the isolation explicit to the Swift concurrency checker.
            MainActor.assumeIsolated {
                self?.tick()
            }
        }
    }

    private func tick() {
        guard state == .playing, !snake.isEmpty else { return }

        direction = nextDir
        let head  = snake[0]
        let newHead = Point(
            x: head.x + direction.dx,
            y: head.y + direction.dy
        )

        // Collision mur
        if newHead.x < 0 || newHead.x >= Self.gridSize ||
           newHead.y < 0 || newHead.y >= Self.gridSize {
            endGame()
            return
        }

        // Collision corps (on exclut le dernier segment car il va être retiré)
        let bodyToCheck = snake.dropLast()
        if bodyToCheck.contains(newHead) {
            endGame()
            return
        }

        // Avancer
        snake.insert(newHead, at: 0)

        if newHead == food {
            // Manger la nourriture
            score     += 10
            foodEaten += 1

            // Accélération toutes les 5 nourritures
            if foodEaten % 5 == 0 {
                currentInterval = max(
                    difficulty.minInterval,
                    currentInterval - difficulty.decrease
                )
            }
            placeFood()
        } else {
            snake.removeLast()
        }

        scheduleTimer()
    }

    private func placeFood() {
        let occupied = Set(snake)
        var free: [Point] = []
        for x in 0..<Self.gridSize {
            for y in 0..<Self.gridSize {
                let p = Point(x: x, y: y)
                if !occupied.contains(p) {
                    free.append(p)
                }
            }
        }
        if free.isEmpty {
            endGame()
            return
        }
        food = free.randomElement()!
    }
}
