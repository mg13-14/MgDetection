import SwiftUI

struct AboutView: View {
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    VStack(spacing: 12) {
                        Image("AppIconImage")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 96, height: 96)
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .shadow(color: Theme.accent.opacity(0.5), radius: 16)

                        Text("Mg检测")
                            .font(.title2.weight(.heavy))
                            .foregroundStyle(.white)

                        Text("版本 1.0.0 (Build 1)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .padding(.top, 12)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Mg检测是一款专为 iOS 打造的安全环境检测工具，集成越狱检测、外挂注入检测、反调试检测与系统完整性校验四大引擎，采用多层交叉验证策略，为您提供精准的设备安全评估。")
                            .font(.footnote)
                            .foregroundStyle(.white.opacity(0.7))
                            .lineSpacing(5)
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassCard()

                    VStack(spacing: 0) {
                        NavigationLink {
                            AcknowledgmentsView()
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.danger.gradient))
                                Text("致谢").font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white.opacity(0.3))
                            }
                            .padding(14)
                        }
                        .buttonStyle(.plain)
                    }
                    .glassCard()
                }
                .padding(20)
            }
        }
        .navigationTitle("关于")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
