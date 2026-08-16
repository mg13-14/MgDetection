import SwiftUI

struct AcknowledgmentsView: View {
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Theme.accentGradient)
                            .frame(width: 110, height: 110)
                            .shadow(color: Theme.accent.opacity(0.6), radius: 20)
                        Text("mg13-14")
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                    }

                    Text("致谢")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)

                    Text("衷心感谢 mg13-14 对本项目的支持与贡献")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .padding(28)
                .glassCard(cornerRadius: 28)
                .padding(.horizontal, 24)

                Spacer()

                Text("Mg检测 · 因你而更安全")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.35))
                    .padding(.bottom, 24)
            }
        }
        .navigationTitle("致谢")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
