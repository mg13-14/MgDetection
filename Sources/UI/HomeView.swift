import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var coordinator: ScanCoordinator
    @AppStorage("deepScan") private var deepScan = true

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    gaugeCard
                    if coordinator.isScanning {
                        scanningCard
                    } else if let report = coordinator.report {
                        resultSection(report)
                    } else {
                        startButton
                    }
                }
                .padding(20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink { SettingsView() } label: {
                    Image(systemName: "gearshape.fill")
                        .foregroundStyle(Theme.accentGradient)
                }
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("Mg检测")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [.white, Theme.accent], startPoint: .leading, endPoint: .trailing)
                )
            Text("iOS 安全环境检测专家")
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.55))
        }
        .padding(.top, 8)
    }

    // MARK: 中央状态环
    private var gaugeCard: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.08), lineWidth: 14)

                Circle()
                    .trim(from: 0, to: ringProgress)
                    .stroke(ringGradient, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .shadow(color: ringColor.opacity(0.6), radius: 10)
                    .animation(.easeOut(duration: 0.6), value: ringProgress)

                VStack(spacing: 4) {
                    if coordinator.isScanning {
                        Text("\(Int(coordinator.progress * 100))%")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("扫描中")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                    } else if let report = coordinator.report {
                        Image(systemName: report.status == .safe ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(ringColor)
                        Text("\(Int(report.score))")
                            .font(.system(size: 40, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("安全评分")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                    } else {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 44))
                            .foregroundStyle(Theme.accentGradient)
                        Text("待检测")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
            }
            .frame(width: 210, height: 210)

            if let report = coordinator.report, !coordinator.isScanning {
                Text(report.status.text)
                    .font(.headline)
                    .foregroundStyle(ringColor)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .glassCard(cornerRadius: 28)
    }

    private var ringProgress: CGFloat {
        if coordinator.isScanning { return CGFloat(coordinator.progress) }
        if let report = coordinator.report { return CGFloat(report.score / 100.0) }
        return 1.0
    }

    private var ringColor: Color {
        if let report = coordinator.report, !coordinator.isScanning {
            return Theme.statusColor(report.status)
        }
        return Theme.accent
    }

    private var ringGradient: AngularGradient {
        AngularGradient(colors: [Theme.accent, Theme.accent2, ringColor],
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360))
    }

    // MARK: 扫描中（分步进度：1/9、2/9 ...）
    private var scanningCard: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Text("\(coordinator.currentStepIndex + 1)/\(coordinator.totalSteps)")
                    .font(.system(.subheadline, design: .rounded).weight(.heavy))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Theme.accentGradient))

                Text(coordinator.currentStepName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)

                Spacer()

                ProgressView().tint(Theme.accent)
            }

            ProgressView(value: coordinator.progress)
                .tint(Theme.accentGradient)

            HStack(spacing: 6) {
                ForEach(0..<coordinator.totalSteps, id: \.self) { i in
                    Capsule()
                        .fill(i <= coordinator.currentStepIndex ? Theme.accent : Color.white.opacity(0.12))
                        .frame(height: 4)
                }
            }
        }
        .padding(20)
        .glassCard()
    }

    private var startButton: some View {
        Button {
            Task { await coordinator.scan(deep: deepScan) }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "bolt.fill")
                Text(deepScan ? "开始深度检测" : "开始快速检测")
                    .fontWeight(.bold)
            }
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                Capsule().fill(Theme.accentGradient)
                    .shadow(color: Theme.accent.opacity(0.5), radius: 12, y: 6)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: 结果
    private func resultSection(_ report: ScanReport) -> some View {
        VStack(spacing: 14) {
            HStack {
                Text("检测引擎")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Text("共 \(report.totalChecks) 项 · 风险 \(report.riskCount) 项")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            }

            ForEach(report.engines) { engine in
                NavigationLink {
                    EngineDetailView(engine: engine)
                } label: {
                    engineRow(engine)
                }
                .buttonStyle(.plain)
            }

            startButton
                .padding(.top, 4)
        }
    }

    private func engineRow(_ engine: EngineReport) -> some View {
        HStack(spacing: 14) {
            Image(systemName: engine.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 42, height: 42)
                .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Theme.accentGradient))

            VStack(alignment: .leading, spacing: 3) {
                Text(engine.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(engine.isSafe ? "全部通过 · \(engine.items.count) 项" : "发现 \(engine.riskCount) 项风险")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
            }

            Spacer()

            Image(systemName: engine.isSafe ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.title3)
                .foregroundStyle(engine.isSafe ? Theme.safe : Theme.danger)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.3))
        }
        .padding(16)
        .glassCard()
    }
}
