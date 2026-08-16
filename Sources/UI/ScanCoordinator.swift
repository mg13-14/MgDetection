import Foundation
import Combine

@MainActor
final class ScanCoordinator: ObservableObject {
    @Published var isScanning = false
    @Published var progress: Double = 0
    @Published var currentStepIndex = 0
    @Published var currentStepName = ""
    @Published var report: ScanReport?

    /// 全部检测步骤（共 9 步），扫描时动态构建
    private(set) var allSteps: [ScanStep] = []

    var totalSteps: Int { allSteps.count }

    func scan(deep: Bool) async {
        guard !isScanning else { return }
        isScanning = true
        report = nil
        progress = 0

        let engines: [DetectionEngine] = [
            JailbreakEngine.shared,
            InjectionEngine.shared,
            DebuggerEngine.shared,
            IntegrityEngine.shared
        ]
        allSteps = engines.flatMap { $0.steps }
        let total = allSteps.count
        let step = 1.0 / Double(total)

        // 按引擎聚合结果
        var reportByEngine: [String: [CheckItem]] = [:]
        var engineOrder: [String] = []
        var engineMeta: [String: (name: String, icon: String)] = [:]
        for engine in engines {
            engineOrder.append(engine.name)
            engineMeta[engine.name] = (engine.name, engine.icon)
            reportByEngine[engine.name] = []
        }

        for (index, scanStep) in allSteps.enumerated() {
            currentStepIndex = index
            currentStepName = scanStep.name
            // 步骤在后台执行，避免阻塞 UI
            let captured = scanStep
            let items = await Task.detached(priority: .userInitiated) { captured.run() }.value
            reportByEngine[scanStep.engine, default: []].append(contentsOf: items)
            // 动画进度
            for i in 1...8 {
                try? await Task.sleep(nanoseconds: deep ? 40_000_000 : 20_000_000)
                progress = Double(index) * step + step * Double(i) / 8.0
            }
        }

        let reports = engineOrder.compactMap { key -> EngineReport? in
            guard let meta = engineMeta[key], let items = reportByEngine[key] else { return nil }
            return EngineReport(name: meta.name, icon: meta.icon, items: items)
        }

        report = ScanReport(engines: reports, date: Date())
        currentStepName = ""
        isScanning = false
    }
}
