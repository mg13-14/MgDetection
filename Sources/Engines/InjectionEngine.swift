import Foundation
import MachO

/// 外挂 / 注入检测引擎
/// 参考主流游戏反作弊方案：dyld 动态库枚举、Frida 特征、Hook 框架库、RWX 内存页扫描
final class InjectionEngine: DetectionEngine {

    static let shared = InjectionEngine()
    private init() {}

    let name = "外挂注入检测"
    let icon = "puzzlepiece.extension"

    var steps: [ScanStep] {
        [
            ScanStep(name: "动态库注入枚举", engine: name) { [self] in
                [checkLoadedDylibs()]
            },
            ScanStep(name: "Frida 插桩检测", engine: name) { [self] in
                [checkFridaArtifacts()]
            },
            ScanStep(name: "外挂工具与 RWX 内存扫描", engine: name) { [self] in
                [checkInjectedFiles(), checkRWXMemory()]
            }
        ]
    }

    // 已知 Hook / 注入框架动态库特征
    private let suspiciousDylibs: [String] = [
        "MobileSubstrate.dylib", "SubstrateLoader.dylib", "SubstrateBootstrap.dylib",
        "SubstrateInserter.dylib", "libhooker.dylib", "ellekit.dylib",
        "FridaGadget.dylib", "frida-agent", "libfrida",
        "SSLKillSwitch2.dylib", "SSLKillSwitch.dylib",
        "libgameplayer", "libh5gg", "libmemedit",
        "Cycript", "cycript", "Reveal", "libreveal",
        "TweakInject", "libsubstrate", "Dobby", "libdobby"
    ]

    // 越狱设备上常见的外挂 / 注入工具文件
    private let suspiciousFiles: [String] = [
        "/usr/sbin/frida-server", "/usr/bin/frida-server", "/usr/lib/frida",
        "/var/mobile/frida-server", "/tmp/frida-server",
        "/usr/bin/cycript", "/usr/lib/libcycript.dylib",
        "/usr/lib/libh5gg.so", "/usr/lib/libmemedit.so",
        "/Library/MobileSubstrate/DynamicLibraries/AntiAntiDebug.dylib",
        "/Library/MobileSubstrate/DynamicLibraries/TSModifier.dylib"
    ]

    // MARK: 1. 枚举进程已加载动态库（dyld 层）
    private func checkLoadedDylibs() -> CheckItem {
        let count = _dyld_image_count()
        for i in 0..<count {
            guard let cName = _dyld_get_image_name(i) else { continue }
            let name = String(cString: cName)
            for pattern in suspiciousDylibs where name.localizedCaseInsensitiveContains(pattern) {
                return CheckItem(title: "动态库枚举", detail: "进程加载可疑动态库：\(name)", passed: false)
            }
        }
        return CheckItem(title: "动态库枚举", detail: "已扫描 \(count) 个加载镜像，未发现 Substrate / Frida / Hook 框架", passed: true)
    }

    // MARK: 2. Frida 特征检测（默认端口 + 文件残留）
    private func checkFridaArtifacts() -> CheckItem {
        // Frida 默认监听 27042 / 27043
        if mg_port_open(27042) == 1 || mg_port_open(27043) == 1 {
            return CheckItem(title: "Frida 插桩", detail: "检测到 Frida 默认通信端口开放", passed: false)
        }
        for path in suspiciousFiles where path.contains("frida") {
            if mg_access(path, F_OK) == 0 {
                return CheckItem(title: "Frida 插桩", detail: "发现 Frida 残留：\(path)", passed: false)
            }
        }
        return CheckItem(title: "Frida 插桩", detail: "未检测到 Frida 端口与文件特征", passed: true)
    }

    // MARK: 3. 外挂 / 注入工具文件检测
    private func checkInjectedFiles() -> CheckItem {
        for path in suspiciousFiles {
            if mg_access(path, F_OK) == 0 {
                return CheckItem(title: "注入工具文件", detail: "发现可疑工具：\(path)", passed: false)
            }
        }
        return CheckItem(title: "注入工具文件", detail: "未发现内存修改器 / 注入器残留", passed: true)
    }

    // MARK: 4. RWX 内存页扫描（JIT 注入 / 自修改代码特征）
    private func checkRWXMemory() -> CheckItem {
        let count = mg_count_rwx_pages()
        if count > 8 {
            return CheckItem(title: "RWX 内存页", detail: "发现 \(count) 个可写可执行内存区域，疑似代码注入", passed: false)
        }
        return CheckItem(title: "RWX 内存页", detail: "内存映射扫描完成，无异常可执行写页", passed: true)
    }
}
