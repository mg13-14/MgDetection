import Foundation

/// 系统完整性引擎
/// 参考游戏反外挂的 Hook 完整性校验与变速器检测：关键函数归属校验、时钟源一致性、可疑 OC 类
final class IntegrityEngine: DetectionEngine {

    static let shared = IntegrityEngine()
    private init() {}

    let name = "系统完整性"
    let icon = "checkmark.seal"

    var steps: [ScanStep] {
        [
            ScanStep(name: "系统完整性与 Hook 校验", engine: name) { [self] in
                [checkFunctionIntegrity(), checkClockConsistency(), checkSuspiciousClasses()]
            }
        ]
    }

    // MARK: 1. 关键系统函数归属校验（dlsym + dladdr 验证是否仍位于系统库，防 inline hook）
    private func checkFunctionIntegrity() -> CheckItem {
        // Darwin 平台 RTLD_DEFAULT 的位模式为 -2
        let rtldDefault = UnsafeMutableRawPointer(bitPattern: -2)
        for name in ["open", "stat", "fork", "sysctl", "access"] {
            guard let sym = dlsym(rtldDefault, name) else { continue }
            var info = Dl_info()
            if dladdr(sym, &info) != 0, let fname = info.dli_fname {
                let lib = String(cString: fname)
                // 系统函数应位于 /usr/lib/system 或 libSystem 下
                if !lib.hasPrefix("/usr/lib/system") && !lib.hasPrefix("/usr/lib/libSystem") {
                    return CheckItem(title: "函数完整性", detail: "\(name) 实现位于非系统库：\(lib)，疑似被 Hook", passed: false)
                }
            }
        }
        return CheckItem(title: "函数完整性", detail: "open / stat / fork / sysctl 均指向系统库，未被劫持", passed: true)
    }

    // MARK: 2. 多时钟源一致性校验（变速器 / 时间篡改检测）
    private func checkClockConsistency() -> CheckItem {
        // 采样两套独立时钟：mach_absolute_time 与 Date 墙钟
        let t0Mach = mach_absolute_time()
        let t0Wall = Date().timeIntervalSince1970
        Thread.sleep(forTimeInterval: 0.3)
        let t1Mach = mach_absolute_time()
        let t1Wall = Date().timeIntervalSince1970

        var timebase = mach_timebase_info_data_t()
        mach_timebase_info(&timebase)
        let machDelta = Double(t1Mach - t0Mach) * Double(timebase.numer) / Double(timebase.denom) / 1e9
        let wallDelta = t1Wall - t0Wall

        // 两套时钟偏差超过 50% 视为异常（变速 / 时间 Hook）
        let drift = abs(machDelta - wallDelta) / max(wallDelta, 0.001)
        if drift > 0.5 {
            return CheckItem(title: "时钟一致性", detail: "mach 时钟与墙钟偏差 \(Int(drift * 100))%，疑似变速 / 时间篡改", passed: false)
        }
        return CheckItem(title: "时钟一致性", detail: "多时钟源采样一致，无变速特征", passed: true)
    }

    // MARK: 3. 可疑 Objective-C 类检测（越狱插件运行时特征）
    private func checkSuspiciousClasses() -> CheckItem {
        let suspicious = ["Cydia", "SBSettings", "Activator", "Liberty", "Shadow",
                          "AdblockPlus", "GamePlayer", "h5gg", "TSProtecter"]
        for name in suspicious {
            if NSClassFromString(name) != nil {
                return CheckItem(title: "运行时类扫描", detail: "检测到越狱插件类：\(name)", passed: false)
            }
        }
        return CheckItem(title: "运行时类扫描", detail: "未发现越狱插件 / 修改器运行时类", passed: true)
    }
}
