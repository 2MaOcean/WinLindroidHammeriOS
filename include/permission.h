#ifndef WLHIOS_PERMISSION_H
#define WLHIOS_PERMISSION_H
#include "types.h"

typedef enum {
    PERM_RESTRICTED = 0,
    PERM_USER = 1,
    PERM_ADMIN = 2,
    PERM_ROOT = 3,
    PERM_SUPERROOT = 4
} perm_level_t;

typedef enum {
    CAP_CAMERA = 1u << 0,
    CAP_MIC = 1u << 1,
    CAP_LOCATION = 1u << 2,
    CAP_FILESYSTEM = 1u << 3,
    CAP_NETWORK = 1u << 4,
    CAP_USB = 1u << 5,
    CAP_KERNEL_HOTSWAP = 1u << 31
} perm_capability_t;

#define PERM_CAP_COUNT 7

const char* perm_level_name(perm_level_t level);
int perm_level_has_gui_entry(perm_level_t level);
int perm_level_can_attempt_kernel_hotswap(perm_level_t level);
int perm_command_is_hidden_from_help(const char* cmd);
int perm_command_allowed(perm_level_t current, const char* cmd);
uint32_t perm_default_capabilities(perm_level_t level);
const char* perm_hotswap_policy_text(void);

// 内核全局当前权限等级（shell 等子系统统一从这里读取）
perm_level_t perm_get_level(void);
// 切换等级并写审计日志；返回 0 成功
int perm_set_level(perm_level_t new_level);
// 当前等级是否拥有某 capability（基于默认策略）
int perm_has_cap(uint32_t cap);

// 尝试解锁 SuperRoot：校验口令（源码中仅存 CRC32，不存明文）。
// 成功切换并审计返回 0；口令错误审计并返回 -1。
int perm_unlock_superroot(const char* passcode);

// 审计日志（内核内存环形缓冲，本次迭代仅记录权限变更与关键拒绝）
void perm_audit_log(const char* event);
void perm_audit_dump(void); // 打印全部审计记录

#endif
