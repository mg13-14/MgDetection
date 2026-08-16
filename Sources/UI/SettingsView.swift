import SwiftUI

struct SettingsView: View {
    @AppStorage("deepScan") private var deepScan = true
    @AppStorage("autoScan") private var autoScan = true

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    section("检测选项") {
                        toggleRow(icon: "scope", title: "深度检测模式",
                                  subtitle: "启用全部 4 大引擎的完整扫描策略", isOn: $deepScan)
                        Divider().background(Color.white.opacity(0.08)).padding(.leading, 58)
                        toggleRow(icon: "arrow.triangle.2.circlepath", title: "启动时自动检测",
                                  subtitle: "打开 App 后自动执行一次安全扫描", isOn: $autoScan)
                    }

                    section("其他") {
                        NavigationLink {
                            AboutView()
                        } label: {
                            linkRow(icon: "info.circle.fill", title: "关于", tint: Theme.accent)
                        }
                        .buttonStyle(.plain)
                    }

                    Text("Mg检测 v1.0.0")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.35))
                        .padding(.top, 8)
                }
                .padding(20)
            }
        }
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.white.opacity(0.5))
                .padding(.leading, 4)
            VStack(spacing: 0) {
                content()
            }
            .glassCard()
        }
    }

    private func toggleRow(icon: String, title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.accentGradient))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                Text(subtitle).font(.caption).foregroundStyle(.white.opacity(0.5))
            }
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(Theme.accent)
        }
        .padding(14)
    }

    private func linkRow(icon: String, title: String, tint: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(tint.gradient))
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.3))
        }
        .padding(14)
    }
}
