import Foundation
import UIKit

/// 越狱检测引擎
/// 综合文件特征、URL Scheme、沙盒写权限、fork 行为、符号链接、系统调用层多重验证
final class JailbreakEngine: DetectionEngine {

    static let shared = JailbreakEngine()
    private init() {}

    let name = "越狱检测"
    let icon = "iphone.gen3"

    var steps: [ScanStep] {
        [
            ScanStep(name: "越狱特征文件扫描", engine: name) { [self] in
                [checkSuspiciousFiles(), checkSystemCallLayer()]
            },
            ScanStep(name: "越狱应用 Scheme 检测", engine: name) { [self] in
                [checkURLSchemes()]
            },
            ScanStep(name: "沙盒完整性验证", engine: name) { [self] in
                [checkSandboxWrite(), checkForkBehavior()]
            },
            ScanStep(name: "符号链接与环境变量检查", engine: name) { [self] in
                [checkSymbolicLinks(), checkEnvVariables()]
            }
        ]
    }

    // MARK: - 可疑文件路径（越狱工具 / 包管理器 / 破解残留）
    private let suspiciousPaths: [String] = [
        "/Applications/Cydia.app",
        "/Applications/Sileo.app",
        "/Applications/Zebra.app",
        "/Applications/Filza.app",
        "/Applications/MTerminal.app",
        "/Applications/blackra1n.app",
        "/Applications/FakeCarrier.app",
        "/Applications/Icy.app",
        "/Applications/IntelliScreen.app",
        "/Applications/SBSettings.app",
        "/Library/MobileSubstrate/MobileSubstrate.dylib",
        "/Library/MobileSubstrate/DynamicLibraries",
        "/bin/bash", "/bin/sh", "/usr/bin/bash", "/usr/bin/sh",
        "/usr/sbin/sshd", "/usr/bin/ssh", "/usr/libexec/sftp-server",
        "/usr/libexec/ssh-keysign", "/etc/ssh/sshd_config",
        "/etc/apt", "/private/var/lib/apt", "/private/var/lib/cydia",
        "/private/var/stash", "/private/var/tmp/cydia.log",
        "/etc/apt/sources.list.d/sileo.sources",
        "/etc/apt/sources.list.d/electra.list",
        "/etc/apt/undecimus/undecimus.list",
        "/var/lib/dpkg/info/mobilesubstrate.md5sums",
        "/System/Library/LaunchDaemons/com.ikey.bbot.plist",
        "/System/Library/LaunchDaemons/com.saurik.Cydia.Startup.plist",
        "/Library/LaunchDaemons/com.ikey.bbot.plist",
        "/Library/MobileSubstrate/DynamicLibraries/PreferenceLoader.dylib",
        "/private/var/mobile/Library/Preferences/ABPattern",
        "/usr/lib/ABDYLD.dylib", "/usr/lib/ABSubLoader.dylib",
        "/usr/sbin/frida-server", "/usr/lib/frida",
        "/.cydia_no_stash", "/.installed_unc0ver", "/.bootstrapped_electra",
        "/jb/lzma", "/jb/offsets.plist", "/jb/jailbreakd.plist",
        "/jb/amfid_payload.dylib", "/jb/libjailbreak.dylib",
        "/usr/lib/libjailbreak.dylib",
        "/usr/share/jailbreak/injectme.plist",
        "/usr/libexec/cydia/firmware.sh",
        "/etc/profile.d/terminal.sh",
        "/private/etc/profile.d/terminal.sh",
        "/private/var/db/stash",
        "/var/mobile/Library/SBSettingsThemes",
        "/var/cache/apt", "/var/log/syslog",
        "/User/Library/SBSettings",
        "/etc/clutch.conf", "/var/bin/clutch", "/var/tmp/clutch.plist",
        "/etc/pirate.conf", "/private/var/tmp/mysa.plist",
        "/private/var/tmp/insatallplists.plist",
        "/private/var/mobile/Library/Preferences/com.i0stools3.i0sconflsts.plist"
    ]

    // MARK: - 越狱生态 URL Scheme
    private let suspiciousSchemes: [String] = [
        "cydia", "sileo", "zbra", "filza", "undecimus",
        "substitute", "activator", "icleaner", "sshterm"
    ]

    // MARK: 1. 高层 API 文件检测
    private func checkSuspiciousFiles() -> CheckItem {
        let fm = FileManager.default
        for path in suspiciousPaths where fm.fileExists(atPath: path) {
            return CheckItem(title: "越狱特征文件", detail: "发现可疑文件：\(path)", passed: false)
        }
        return CheckItem(title: "越狱特征文件", detail: "未发现 Cydia / Sileo / Substrate 等特征文件", passed: true)
    }

    // MARK: 2. 系统调用层验证（open / access / stat，绕过被 Hook 的 FileManager）
    private func checkSystemCallLayer() -> CheckItem {
        for path in suspiciousPaths {
            let fd = mg_open(path, O_RDONLY)
            if fd >= 0 { close(fd); return fail("系统调用层验证", "发现可打开文件：\(path)") }
            if mg_access(path, F_OK) == 0 { return fail("系统调用层验证", "发现可访问文件：\(path)") }
            var st = stat()
            if mg_stat(path, &st) == 0 { return fail("系统调用层验证", "stat 命中：\(path)") }
        }
        return CheckItem(title: "系统调用层验证", detail: "open / access / stat 直接系统调用均无异常", passed: true)
    }

    // MARK: 3. URL Scheme 检测
    private func checkURLSchemes() -> CheckItem {
        for scheme in suspiciousSchemes {
            if let url = URL(string: "\(scheme)://") {
                if UIApplication.shared.canOpenURL(url) {
                    return fail("越狱应用 Scheme", "检测到 \(scheme):// 可被打开")
                }
            }
        }
        return CheckItem(title: "越狱应用 Scheme", detail: "未检测到 Cydia / Sileo / Zebra 等越狱应用", passed: true)
    }

    // MARK: 4. 沙盒写权限检测（沙盒外目录不应可写）
    private func checkSandboxWrite() -> CheckItem {
        let testPath = "/private/mg_sandbox_probe.txt"
        let probe = "MgDetection"
        do {
            try probe.write(toFile: testPath, atomically: true, encoding: .utf8)
            try? FileManager.default.removeItem(atPath: testPath)
            return fail("沙盒完整性", "沙盒外目录可写，完整性受损")
        } catch {
            return CheckItem(title: "沙盒完整性", detail: "沙盒外目录不可写，沙盒机制正常", passed: true)
        }
    }

    // MARK: 5. fork 行为检测（沙盒内 fork 应失败）
    private func checkForkBehavior() -> CheckItem {
        let pid = mg_fork()
        if pid == 0 {
            // 子进程：立即退出，避免污染主进程
            _exit(0)
        } else if pid > 0 {
            return fail("fork 行为", "fork() 调用成功，违反沙盒约束")
        }
        return CheckItem(title: "fork 行为", detail: "fork() 被系统拒绝，符合沙盒预期", passed: true)
    }

    // MARK: 6. 异常符号链接检测（越狱 stash 机制特征）
    private func checkSymbolicLinks() -> CheckItem {
        let linkTargets = ["/Applications", "/Library/Ringtones", "/Library/Wallpaper",
                           "/usr/include", "/usr/libexec", "/usr/share",
                           "/var/lib", "/private/var"]
        for path in linkTargets {
            var st = stat()
            if mg_lstat(path, &st) == 0 && (st.st_mode & S_IFLNK) != 0 {
                return fail("符号链接", "系统目录为符号链接：\(path)")
            }
        }
        return CheckItem(title: "符号链接", detail: "系统目录无异常符号链接（stash 特征）", passed: true)
    }

    // MARK: 7. 环境变量检测（DYLD_INSERT_LIBRARIES 注入特征）
    private func checkEnvVariables() -> CheckItem {
        if getenv("DYLD_INSERT_LIBRARIES") != nil {
            return fail("环境变量", "检测到 DYLD_INSERT_LIBRARIES 注入")
        }
        return CheckItem(title: "环境变量", detail: "无 DYLD 注入类环境变量", passed: true)
    }

    private func fail(_ title: String, _ detail: String) -> CheckItem {
        CheckItem(title: title, detail: detail, passed: false)
    }
}
