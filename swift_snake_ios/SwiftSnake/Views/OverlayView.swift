import SwiftUI

struct OverlayView: View {
    var model: GameModel

    @State private var pulseScale: CGFloat = 1.0

    var isVisible: Bool {
        model.state == .start || model.state == .gameover
    }

    var body: some View {
        if isVisible {
            ZStack {
                Theme.overlayBG
                    .ignoresSafeArea()

                VStack(spacing: 24) {
                    // Titre
                    Text(model.state == .gameover ? "GAME OVER" : "SNAKE")
                        .font(.system(size: 48, weight: .black, design: .monospaced))
                        .foregroundStyle(Theme.accent)
                        .shadow(color: Theme.accent.opacity(0.5), radius: 12)

                    // Score section (game over uniquement)
                    if model.state == .gameover {
                        VStack(spacing: 8) {
                            HStack(spacing: 32) {
                                scoreItem(label: "SCORE", value: model.score)
                                scoreItem(label: "MEILLEUR", value: model.highScore, color: Theme.accent)
                            }

                            if model.isNewRecord {
                                Text("NOUVEAU RECORD !")
                                    .font(.system(.callout, design: .monospaced).bold())
                                    .foregroundStyle(Theme.accent)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .strokeBorder(Theme.accent, lineWidth: 1.5)
                                    )
                                    .scaleEffect(pulseScale)
                                    .onAppear {
                                        withAnimation(
                                            .easeInOut(duration: 0.8)
                                            .repeatForever(autoreverses: true)
                                        ) {
                                            pulseScale = 1.08
                                        }
                                    }
                                    .onDisappear {
                                        pulseScale = 1.0
                                    }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Theme.gridLine)
                        )
                    }

                    // Sélecteur de difficulté
                    VStack(spacing: 10) {
                        Text("DIFFICULTÉ")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(Theme.textDim)

                        HStack(spacing: 8) {
                            ForEach(Difficulty.allCases) { diff in
                                difficultyButton(diff)
                            }
                        }
                    }

                    // Bouton jouer / rejouer
                    Button {
                        model.startGame()
                    } label: {
                        Text(model.state == .gameover ? "REJOUER" : "JOUER")
                            .font(.system(.headline, design: .monospaced).bold())
                            .foregroundStyle(Theme.background)
                            .padding(.horizontal, 48)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Theme.accent)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(28)
                .frame(maxWidth: 360)
            }
            .transition(.opacity)
            .animation(.easeInOut(duration: 0.25), value: isVisible)
        }
    }

    // MARK: - Helpers

    @ViewBuilder
    private func scoreItem(label: String, value: Int, color: Color = .white) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(.caption2, design: .monospaced))
                .foregroundStyle(Theme.textDim)
            Text("\(value)")
                .font(.system(.title, design: .monospaced).bold())
                .foregroundStyle(color)
        }
    }

    @ViewBuilder
    private func difficultyButton(_ diff: Difficulty) -> some View {
        let isActive = model.difficulty == diff
        Button {
            model.difficulty = diff
        } label: {
            Text(diff.label)
                .font(.system(.caption, design: .monospaced).bold())
                .foregroundStyle(isActive ? Theme.background : Theme.textDim)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isActive ? Theme.buttonActive : Theme.buttonInactive)
                )
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isActive)
    }
}
