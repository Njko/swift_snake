import SwiftUI

struct ScoreBarView: View {
    var model: GameModel

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("SCORE")
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(Theme.textDim)
                Text("\(model.score)")
                    .font(.system(.title2, design: .monospaced).bold())
                    .foregroundStyle(Theme.text)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.2), value: model.score)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("MEILLEUR")
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(Theme.textDim)
                Text("\(model.highScore)")
                    .font(.system(.title2, design: .monospaced).bold())
                    .foregroundStyle(Theme.accent)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.2), value: model.highScore)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Theme.gridLine)
    }
}
