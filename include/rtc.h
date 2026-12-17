#ifndef WLHIOS_RTC_H
#define WLHIOS_RTC_H
#include "types.h"

// v0.6.33 CMOS RTC（读时/分/秒，BCD/12h 自动换算）
int rtc_read(uint8_t* hour, uint8_t* minute, uint8_t* second);

#endif
