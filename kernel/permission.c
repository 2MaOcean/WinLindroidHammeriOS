#include "permission.h"
#include "console.h"

// 五级权限模型 + Capability 授权 + 审计日志
// v0.3：权限等级从 shell 局部变量升级为内核全局状态，
//       新增 capability 查询与内存环形审计日志。

static perm_level_t g_level = PERM_USER;

// 环形审计日志：16 条 × 96 字节
#define AUDIT_SLOTS 16
#define AUDIT_LEN 96
static char audit_buf[AUDIT_SLOTS][AUDIT_LEN];
static int audit_head = 0;   // 下一条写入位置
static int audit_count = 0;

static int streq(const char* a, const char* b) {
    if (!a || !b) return 0;
    while (*a && *b) { if (*a != *b) return 0; a++; b++; }
    return *a == *b;
}

const char* perm_level_name(perm_level_t l) {
    switch (l) {
    case PERM_RESTRICTED: return "Restricted";
    case PERM_USER: return "User";
    case PERM_ADMIN: return "Admin";
    case PERM_ROOT: return "Root";
    case PERM_SUPERROOT: return "SuperRoot";
    default: return "Unknown";
    }
}

int perm_level_has_gui_entry(perm_level_t l) { return l == PERM_USER || l == PERM_ADMIN || l == PERM_ROOT; }
int perm_level_can_attempt_kernel_hotswap(perm_level_t l) { return l == PERM_SUPERROOT; }
int perm_command_is_hidden_from_help(const char* c) {
    return streq(c, "unlock-superroot") || streq(c, "enter-restricted");
}

int perm_command_allowed(perm_level_t cur, const char* cmd) {
    (void)cur; // 当前策略不按等级限制（口令/降权各有门槛）
    if (streq(cmd, "help")) return 1;
    // 解锁门槛是口令本身（perm_unlock_superroot 校验），不再按等级限制尝试
    if (streq(cmd, "unlock-superroot")) return 1;
    // 降权（进入 Restricted 沙盒）任何等级都允许
    if (streq(cmd, "enter-restricted")) return 1;
    return 0;
}

uint32_t perm_default_capabilities(perm_level_t l) {
    switch (l) {
    case PERM_RESTRICTED: return 0;
    case PERM_USER: return CAP_FILESYSTEM | CAP_NETWORK;
    case PERM_ADMIN:
    case PERM_ROOT: return CAP_CAMERA | CAP_MIC | CAP_LOCATION | CAP_FILESYSTEM | CAP_NETWORK | CAP_USB;
    case PERM_SUPERROOT: return CAP_CAMERA | CAP_MIC | CAP_LOCATION | CAP_FILESYSTEM | CAP_NETWORK | CAP_USB | CAP_KERNEL_HOTSWAP;
    default: return 0;
    }
}

const char* perm_hotswap_policy_text(void) {
    return "Only SuperRoot may attempt kernel hotswap after offline key + physical confirmation + forced snapshot; all others forbidden.";
}

perm_level_t perm_get_level(void) {
    return g_level;
}

void perm_audit_log(const char* event) {
    // 拷贝进环形缓冲，自动覆盖最旧记录
    char* slot = audit_buf[audit_head];
    int i = 0;
    while (event[i] && i < AUDIT_LEN - 1) { slot[i] = event[i]; i++; }
    slot[i] = '\0';
    audit_head = (audit_head + 1) % AUDIT_SLOTS;
    if (audit_count < AUDIT_SLOTS) audit_count++;
}

int perm_set_level(perm_level_t new_level) {
    if (new_level > PERM_SUPERROOT) return -1;
    perm_level_t old = g_level;
    g_level = new_level;

    // 审计日志
    char rec[AUDIT_LEN];
    const char* prefix = "[AUDIT] perm ";
    int p = 0;
    while (prefix[p] && p < AUDIT_LEN - 1) { rec[p] = prefix[p]; p++; }
    const char* o = perm_level_name(old);
    while (*o && p < AUDIT_LEN - 24) rec[p++] = *o++;
    const char* arrow = " -> ";
    const char* a = arrow;
    while (*a && p < AUDIT_LEN - 24) rec[p++] = *a++;
    const char* n = perm_level_name(new_level);
    while (*n && p < AUDIT_LEN - 2) rec[p++] = *n++;
    rec[p] = '\0';
    perm_audit_log(rec);
    return 0;
}

int perm_has_cap(uint32_t cap) {
    return (perm_default_capabilities(g_level) & cap) != 0;
}

// ---------- SuperRoot 口令认证 ----------
// 演示口令：wlhios-2026。仓库公开，源码只存 CRC32 不存明文；
// 真实部署应换为密钥文件/U 盘物理密钥（见 docs/PERMISSIONS.md）。
#define WLH_SUPERROOT_PASSCODE_CRC32 0xcac036cau

static uint32_t crc32_simple(const char* s) {
    uint32_t crc = 0xFFFFFFFFu;
    while (*s) {
        crc ^= (uint8_t)*s++;
        for (int k = 0; k < 8; k++)
            crc = (crc >> 1) ^ (0xEDB88320u & (uint32_t)(-(int32_t)(crc & 1)));
    }
    return ~crc;
}

int perm_unlock_superroot(const char* passcode) {
    if (!passcode || crc32_simple(passcode) != WLH_SUPERROOT_PASSCODE_CRC32) {
        perm_audit_log("[AUDIT] DENIED unlock-superroot (bad passcode)");
        return -1;
    }
    perm_set_level(PERM_SUPERROOT);
    return 0;
}

void perm_audit_dump(void) {
    if (audit_count == 0) {
        console_puts("(audit log empty)\n");
        return;
    }
    // 从最旧一条开始按序打印
    int start = (audit_count < AUDIT_SLOTS)
        ? 0
        : audit_head; // 已写满时最旧的是 audit_head 指向的下一条
    if (audit_count == AUDIT_SLOTS) start = audit_head;
    for (int i = 0; i < audit_count; i++) {
        console_puts(audit_buf[(start + i) % AUDIT_SLOTS]);
        console_puts("\n");
    }
    console_flush(); // 统一排空：大输出后强制等 UART 发完（与 cat 同一修复路径）
}
