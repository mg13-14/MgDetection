import SwiftUI

struct EngineDetailView: View {
    let engine: EngineReport

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    HStack(spacing: 14) {
                        Image(systemName: engine.icon)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 52, height: 52)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.accentGradient))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(engine.name)
                                .font(.title3.weight(.bold))
                                .foregroundStyle(.white)
                            Text(engine.isSafe ? "该引擎全部检测项通过" : "发现 \(engine.riskCount) 项风险")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.55))
                        }
                        Spacer()
                    }
                    .padding(18)
                    .glassCard()

                    ForEach(engine.items) { item in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: item.passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(item.passed ? Theme.safe : Theme.danger)
                                .padding(.top, 2)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                Text(item.detail)
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.55))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(16)
                        .glassCard(cornerRadius: 16)
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle(engine.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
