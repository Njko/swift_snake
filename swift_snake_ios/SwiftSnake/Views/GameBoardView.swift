import SwiftUI

struct GameBoardView: View {
    var model: GameModel

    var body: some View {
        // Extraire les données observées ici dans body pour garantir
        // que le tracking @Observable les enregistre correctement.
        let snake     = model.snake
        let food      = model.food
        let direction = model.direction

        GeometryReader { geo in
            let boardSize = min(geo.size.width, geo.size.height)
            let cellSize  = boardSize / CGFloat(GameModel.gridSize)

            Canvas { context, _ in
                drawBackground(context: context, boardSize: boardSize, cellSize: cellSize)
                drawFood(context: context, food: food, cellSize: cellSize)
                drawSnake(context: context, snake: snake, direction: direction, cellSize: cellSize)
            }
            .frame(width: boardSize, height: boardSize)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .gesture(
                DragGesture(minimumDistance: 20)
                    .onEnded { value in
                        handleSwipe(translation: value.translation)
                    }
            )
        }
        .background(Theme.background)
    }

    // MARK: - Drawing

    private func drawBackground(context: GraphicsContext, boardSize: CGFloat, cellSize: CGFloat) {
        // Fond principal
        context.fill(
            Path(CGRect(origin: .zero, size: CGSize(width: boardSize, height: boardSize))),
            with: .color(Theme.background)
        )

        // Lignes de grille légères
        var gridPath = Path()
        for i in 0...GameModel.gridSize {
            let x = CGFloat(i) * cellSize
            let y = CGFloat(i) * cellSize
            gridPath.move(to: CGPoint(x: x, y: 0))
            gridPath.addLine(to: CGPoint(x: x, y: boardSize))
            gridPath.move(to: CGPoint(x: 0, y: y))
            gridPath.addLine(to: CGPoint(x: boardSize, y: y))
        }
        context.stroke(gridPath, with: .color(Theme.gridLine), lineWidth: 0.5)
    }

    private func drawFood(context: GraphicsContext, food: Point, cellSize: CGFloat) {
        let padding  = cellSize * 0.1
        let rect     = CGRect(
            x: CGFloat(food.x) * cellSize + padding,
            y: CGFloat(food.y) * cellSize + padding,
            width:  cellSize - padding * 2,
            height: cellSize - padding * 2
        )
        let center   = CGPoint(x: rect.midX, y: rect.midY)
        let radius   = (cellSize - padding * 2) / 2

        // Corps (cercle rouge)
        let bodyPath = Path(ellipseIn: rect)
        context.fill(bodyPath, with: .color(Theme.foodBody))

        // Reflet (petit cercle clair en haut à gauche)
        let highlightRadius = radius * 0.28
        let highlightRect   = CGRect(
            x: center.x - radius * 0.35 - highlightRadius,
            y: center.y - radius * 0.45 - highlightRadius,
            width:  highlightRadius * 2,
            height: highlightRadius * 2
        )
        context.fill(Path(ellipseIn: highlightRect), with: .color(Theme.foodHighlight))

        // Tige (petit rectangle brun en haut)
        let stemWidth:  CGFloat = cellSize * 0.08
        let stemHeight: CGFloat = cellSize * 0.18
        let stemRect = CGRect(
            x: center.x - stemWidth / 2,
            y: CGFloat(food.y) * cellSize + padding * 0.2,
            width:  stemWidth,
            height: stemHeight
        )
        context.fill(Path(stemRect), with: .color(Theme.foodStem))
    }

    private func drawSnake(
        context: GraphicsContext,
        snake: [Point],
        direction: Direction,
        cellSize: CGFloat
    ) {
        guard !snake.isEmpty else { return }

        let count  = snake.count
        let corner = cellSize * 0.3

        for (index, segment) in snake.enumerated() {
            let isHead  = index == 0
            let t       = Double(index) / Double(max(count - 1, 1))  // 0 → tête, 1 → queue
            let opacity = 1.0 - t * 0.4                               // 1.0 → 0.6

            let color   = isHead
                ? Theme.snakeHead
                : Theme.snakeBody.opacity(opacity)

            let padding: CGFloat = cellSize * 0.06
            let rect = CGRect(
                x: CGFloat(segment.x) * cellSize + padding,
                y: CGFloat(segment.y) * cellSize + padding,
                width:  cellSize - padding * 2,
                height: cellSize - padding * 2
            )

            var segPath = Path()
            segPath.addRoundedRect(
                in: rect,
                cornerSize: CGSize(width: corner, height: corner)
            )
            context.fill(segPath, with: .color(color))

            if isHead {
                drawEyes(context: context, rect: rect, direction: direction, cellSize: cellSize)
            }
        }
    }

    private func drawEyes(
        context: GraphicsContext,
        rect: CGRect,
        direction: Direction,
        cellSize: CGFloat
    ) {
        let eyeRadius = cellSize * 0.09
        let center    = CGPoint(x: rect.midX, y: rect.midY)

        let eyePositions: (CGPoint, CGPoint)
        switch direction {
        case .right:
            eyePositions = (
                CGPoint(x: center.x + cellSize * 0.18, y: center.y - cellSize * 0.18),
                CGPoint(x: center.x + cellSize * 0.18, y: center.y + cellSize * 0.18)
            )
        case .left:
            eyePositions = (
                CGPoint(x: center.x - cellSize * 0.18, y: center.y - cellSize * 0.18),
                CGPoint(x: center.x - cellSize * 0.18, y: center.y + cellSize * 0.18)
            )
        case .up:
            eyePositions = (
                CGPoint(x: center.x - cellSize * 0.18, y: center.y - cellSize * 0.18),
                CGPoint(x: center.x + cellSize * 0.18, y: center.y - cellSize * 0.18)
            )
        case .down:
            eyePositions = (
                CGPoint(x: center.x - cellSize * 0.18, y: center.y + cellSize * 0.18),
                CGPoint(x: center.x + cellSize * 0.18, y: center.y + cellSize * 0.18)
            )
        }

        for eyeCenter in [eyePositions.0, eyePositions.1] {
            let eyeRect = CGRect(
                x: eyeCenter.x - eyeRadius,
                y: eyeCenter.y - eyeRadius,
                width:  eyeRadius * 2,
                height: eyeRadius * 2
            )
            context.fill(Path(ellipseIn: eyeRect), with: .color(Theme.snakeEye))
        }
    }

    // MARK: - Gesture

    private func handleSwipe(translation: CGSize) {
        let dx = translation.width
        let dy = translation.height
        if abs(dx) > abs(dy) {
            model.requestDirection(dx > 0 ? .right : .left)
        } else {
            model.requestDirection(dy > 0 ? .down : .up)
        }
    }
}
