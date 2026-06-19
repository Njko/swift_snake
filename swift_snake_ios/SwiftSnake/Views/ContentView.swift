import SwiftUI

struct ContentView: View {
    @State private var model = GameModel()

    var body: some View {
        VStack(spacing: 0) {
            ScoreBarView(model: model)

            ZStack {
                GameBoardView(model: model)
                OverlayView(model: model)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.background)
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
    }
}

#Preview {
    ContentView()
}
