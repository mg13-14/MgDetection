#ifndef MgDetection_Bridging_Header_h
#define MgDetection_Bridging_Header_h

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <errno.h>
#include <dlfcn.h>
#include <pthread.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <sys/statvfs.h>
#include <sys/statfs.h>
#include <sys/sysctl.h>
#include <sys/socket.h>
#include <sys/mman.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <mach/mach.h>
#include <mach/mach_time.h>
#include <mach-o/dyld.h>

// 直接系统调用层（绕过可被 Hook 的 libc 高层封装）
static inline int mg_open(const char *path, int flags) {
    return open(path, flags);
}

static inline int mg_access(const char *path, int mode) {
    return access(path, mode);
}

static inline int mg_stat(const char *path, struct stat *st) {
    return stat(path, st);
}

static inline int mg_lstat(const char *path, struct stat *st) {
    return lstat(path, st);
}

static inline int mg_fork(void) {
    return (int)fork();
}

// 检测调试器附加（P_TRACED 标志）
static inline int mg_is_traced(void) {
    int name[4];
    struct kinfo_proc info;
    size_t size = sizeof(info);
    memset(&info, 0, size);
    name[0] = CTL_KERN;
    name[1] = KERN_PROC;
    name[2] = KERN_PROC_PID;
    name[3] = getpid();
    if (sysctl(name, 4, &info, &size, NULL, 0) != 0) { return 0; }
    return ((info.kp_proc.p_flag & P_TRACED) != 0) ? 1 : 0;
}

// 阻止调试器附加
static inline int mg_deny_attach(void) {
    typedef int (*ptrace_ptr_t)(int _request, pid_t _pid, caddr_t _addr, int _data);
    ptrace_ptr_t ptrace_ptr = (ptrace_ptr_t)dlsym(RTLD_DEFAULT, "ptrace");
    if (ptrace_ptr != NULL) {
        return ptrace_ptr(31 /* PT_DENY_ATTACH */, 0, NULL, 0);
    }
    return -1;
}

// 探测本地端口是否被监听（如 Frida 默认 27042）
static inline int mg_port_open(int port) {
    int sock = socket(AF_INET, SOCK_STREAM, 0);
    if (sock < 0) { return 0; }
    struct sockaddr_in addr;
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_port = htons((uint16_t)port);
    addr.sin_addr.s_addr = inet_addr("127.0.0.1");
    int result = connect(sock, (struct sockaddr *)&addr, sizeof(addr));
    close(sock);
    return (result == 0) ? 1 : 0;
}

// 扫描进程内存映射，统计 RWX（可读可写可执行）页面
static inline int mg_count_rwx_pages(void) {
    vm_address_t address = 0;
    int count = 0;
    while (1) {
        vm_size_t regionSize = 0;
        struct vm_region_basic_info_64 info;
        mach_msg_type_number_t infoCount = VM_REGION_BASIC_INFO_COUNT_64;
        mach_port_t objectName = MACH_PORT_NULL;
        kern_return_t kr = vm_region_64(mach_task_self(), &address, &regionSize,
                                        VM_REGION_BASIC_INFO_64, (vm_region_info_t)&info,
                                        &infoCount, &objectName);
        if (kr != KERN_SUCCESS) { break; }
        if (regionSize == 0) { break; }
        if ((info.protection & (VM_PROT_READ | VM_PROT_WRITE | VM_PROT_EXECUTE)) ==
            (VM_PROT_READ | VM_PROT_WRITE | VM_PROT_EXECUTE)) {
            count++;
        }
        address += regionSize;
        if (count > 64) { break; }
    }
    return count;
}

#endif /* MgDetection_Bridging_Header_h */
