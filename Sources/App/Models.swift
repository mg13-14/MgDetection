import Foundation

enum ScanStatus {
    case safe
    case warning
    case danger

    var text: String {
        switch self {
        case .safe: return "设备安全"
        case .warning: return "存在风险"
        case .danger: return "高危环境"
        }
    }
}

struct ScanStep {
    let name: String
    let engine: String
    let run: () -> [CheckItem]
}

protocol DetectionEngine {
    var name: String { get }
    var icon: String { get }
    var steps: [ScanStep] { get }
}

struct CheckItem: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let passed: Bool
}

struct EngineReport: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let items: [CheckItem]

    var riskCount: Int { items.filter { !$0.passed }.count }
    var isSafe: Bool { riskCount == 0 }
}

struct ScanReport {
    let engines: [EngineReport]
    let date: Date

    var totalChecks: Int { engines.reduce(0) { $0 + $1.items.count } }
    var riskCount: Int { engines.reduce(0) { $0 + $1.riskCount } }

    var status: ScanStatus {
        if riskCount == 0 { return .safe }
        return riskCount >= 3 ? .danger : .warning
    }

    var score: Double {
        guard totalChecks > 0 else { return 100 }
        return max(0, 100 - Double(riskCount) * 100.0 / Double(totalChecks))
    }
}
