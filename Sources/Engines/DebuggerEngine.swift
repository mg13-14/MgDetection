import Foundation

/// 反调试检测引擎
/// 参考游戏反外挂的调试器附加检测：P_TRACED 标志、PT_DENY_ATTACH、调试端口、父子进程异常
final class DebuggerEngine {

    static let shared = DebuggerEngine()
    private init() {}

    func run() -> EngineReport {
        var items: [CheckItem] = []

        items.append(checkTracedFlag())
        items.append(checkDebugPorts())
        items.append(checkParentProcess())
        items.append(enableDenyAttach())

        return EngineReport(name: "反调试检测", icon: "ant", items: items)
    }

    // MARK: 1. sysctl 检测 P_TRACED（是否被调试器附加）
    private func checkTracedFlag() -> CheckItem {
        if mg_is_traced() == 1 {
            return CheckItem(title: "调试器附加", detail: "进程 P_TRACED 标志置位，正被调试", passed: false)
        }
        return CheckItem(title: "调试器附加", detail: "sysctl 内核查询未发现调试器附加", passed: true)
    }

    // MARK: 2. 常见调试 / 插桩端口探测
    private func checkDebugPorts() -> CheckItem {
        // LLDB / debugserver 常用端口、Frida、Cycript 默认端口
        let ports: [Int32] = [27042, 27043, 8080, 4444, 12345]
        for port in ports {
            if mg_port_open(port) == 1 {
                return CheckItem(title: "调试端口", detail: "本地端口 \(port) 开放，疑似调试服务", passed: false)
            }
        }
        return CheckItem(title: "调试端口", detail: "未探测到调试 / 插桩服务端口", passed: true)
    }

    // MARK: 3. 父进程异常检测（正常应由 launchd 启动）
    private func checkParentProcess() -> CheckItem {
        let ppid = getppid()
        // 正常 iOS 应用父进程为 launchd(1)
        if ppid != 1 {
            return CheckItem(title: "启动来源", detail: "父进程 PID \(ppid) 非 launchd，疑似被工具拉起", passed: false)
        }
        return CheckItem(title: "启动来源", detail: "进程由 launchd 正常拉起", passed: true)
    }

    // MARK: 4. 主动防御：PT_DENY_ATTACH 阻止后续调试附加
    private func enableDenyAttach() -> CheckItem {
        _ = mg_deny_attach()
        return CheckItem(title: "防附加保护", detail: "已启用 PT_DENY_ATTACH 主动防御", passed: true)
    }
}
