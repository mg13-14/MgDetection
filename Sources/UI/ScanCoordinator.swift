import Foundation
import Combine

@MainActor
final class ScanCoordinator: ObservableObject {
    @Published var isScanning = false
    @Published var progress: Double = 0
    @Published var currentStage = ""
    @Published var report: ScanReport?

    func scan(deep: Bool) async {
        guard !isScanning else { return }
        isScanning = true
        report = nil
        progress = 0

        let stages: [(String, () -> EngineReport)] = [
            ("越狱特征扫描", { JailbreakEngine.shared.run() }),
            ("注入与外挂扫描", { InjectionEngine.shared.run() }),
            ("调试器附加扫描", { DebuggerEngine.shared.run() }),
            ("系统完整性校验", { IntegrityEngine.shared.run() })
        ]

        var reports: [EngineReport] = []
        let step = 1.0 / Double(stages.count)

        for (index, stage) in stages.enumerated() {
            currentStage = stage.0
            // 引擎在后台执行，避免阻塞 UI
            let report = await Task.detached(priority: .userInitiated) { stage.1() }.value
            reports.append(report)
            // 动画进度
            for i in 1...10 {
                try? await Task.sleep(nanoseconds: deep ? 45_000_000 : 25_000_000)
                progress = Double(index) * step + step * Double(i) / 10.0
            }
        }

        report = ScanReport(engines: reports, date: Date())
        currentStage = ""
        isScanning = false
    }
}
