import SwiftUI

struct ResultView: View {
    let title: String
    let score: Int
    let mode: GameMode
    let isNewHighScore: Bool
    let accentColor: Color
    let onPlayAgain: () -> Void
    let onViewHistory: () -> Void

    var shareString: String {
        "I just scored \(score) on \(mode.rawValue) — beat that!"
    }

    var body: some View {
        VStack(spacing: 22) {
            Image(systemName: isNewHighScore ? "crown.fill" : "flag.checkered")
                .font(.system(size: 54))
                .foregroundStyle(isNewHighScore ? .yellow : accentColor)
                .symbolEffect(.bounce, value: isNewHighScore)

            Text(title)
                .font(.largeTitle.weight(.black))

            if isNewHighScore {
                Text("NEW HIGH SCORE!")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.yellow.opacity(0.25)))
                    .foregroundColor(.orange)
            }

            VStack(spacing: 6) {
                Text("\(score)")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundColor(accentColor)
                Text("Final Score")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            ShareLink(item: shareString) {
                Label("Share Your Score", systemImage: "square.and.arrow.up")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(.white.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(BouncyButtonStyle())

            VStack(spacing: 12) {
                Button(action: {
                    onPlayAgain()
                }) {
                    Text("Play Again")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(accentColor)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(BouncyButtonStyle())

                Button(action: {
                    onViewHistory()
                }) {
                    Label("View Play History", systemImage: "clock.arrow.circlepath")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(accentColor)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(accentColor.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(BouncyButtonStyle())
            }
        }
        .padding(30)
    }
}
