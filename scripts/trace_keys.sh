#!/bin/bash
# Ghi lại phím thô mà macOS nhận được, để tìm phím phát sinh ngoài ý muốn
# (ví dụ gõ "theem" nhưng hệ thống nhận thêm phím f -> ra "thềm").
#
# Cách dùng trên máy bị lỗi:
#   bash scripts/trace_keys.sh
# rồi gõ đúng từ đang lỗi, bấm Ctrl + C để dừng. Kết quả in ra màn hình.
#
# Lưu ý: chương trình chỉ đọc mã phím (keycode) và ký tự, KHÔNG ghi ra file,
# KHÔNG gửi đi đâu. Đừng gõ mật khẩu trong lúc chạy.
set -euo pipefail

SRC=$(mktemp /tmp/mvk_trace_keys.XXXXXX.m)
BIN="${SRC%.m}"
trap 'rm -f "$SRC" "$BIN"' EXIT

cat > "$SRC" <<'OBJC'
#import <Cocoa/Cocoa.h>

static CFAbsoluteTime gPrev = 0;

static CGEventRef cb(CGEventTapProxy proxy, CGEventType type, CGEventRef ev, void *ctx) {
    if (type == kCGEventTapDisabledByTimeout || type == kCGEventTapDisabledByUserInput) {
        CGEventTapEnable((CFMachPortRef)ctx, true);
        return ev;
    }
    if (type != kCGEventKeyDown) return ev;

    CGKeyCode code = (CGKeyCode)CGEventGetIntegerValueField(ev, kCGKeyboardEventKeycode);
    int64_t autorepeat = CGEventGetIntegerValueField(ev, kCGKeyboardEventAutorepeat);
    int64_t srcState = CGEventGetIntegerValueField(ev, kCGEventSourceStateID);
    int64_t pid = CGEventGetIntegerValueField(ev, kCGEventSourceUnixProcessID);

    UniChar buf[8] = {0}; UniCharCount n = 0;
    CGEventKeyboardGetUnicodeString(ev, 8, &n, buf);
    char txt[32] = {0};
    for (UniCharCount i = 0; i < n && i < 8; i++) {
        if (buf[i] >= 32 && buf[i] < 127) txt[strlen(txt)] = (char)buf[i];
        else snprintf(txt + strlen(txt), sizeof(txt) - strlen(txt), "U+%04X", buf[i]);
    }

    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    double gap = gPrev > 0 ? (now - gPrev) * 1000.0 : 0;
    gPrev = now;

    // srcState 1 = phím do phần cứng/HID; khác 1 = do phần mềm phát ra.
    const char *origin = (srcState == kCGEventSourceStateHIDSystemState) ? "ban phim" : "phan mem";
    NSRunningApplication *app = pid > 0 ? [NSRunningApplication runningApplicationWithProcessIdentifier:(pid_t)pid] : nil;

    printf("keycode=%-3d '%s' %-9s %s%s  cach phim truoc %.0fms  %s\n",
           code, txt, origin,
           app ? app.localizedName.UTF8String : (pid > 0 ? "pid?" : "-"),
           autorepeat ? "  [LAP PHIM]" : "",
           gap,
           (srcState != kCGEventSourceStateHIDSystemState) ? "<== KHONG PHAI TU BAN PHIM" : "");
    fflush(stdout);
    return ev;
}

int main(void) {
    @autoreleasepool {
        if (!AXIsProcessTrusted()) {
            printf("Can cap quyen Tro nang (Accessibility) cho Terminal roi chay lai.\n");
            return 1;
        }
        CFMachPortRef tap = CGEventTapCreate(kCGSessionEventTap, kCGTailAppendEventTap,
                                             kCGEventTapOptionListenOnly,
                                             CGEventMaskBit(kCGEventKeyDown), cb, NULL);
        if (!tap) { printf("Khong tao duoc event tap.\n"); return 1; }
        CFRunLoopSourceRef src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0);
        CFRunLoopAddSource(CFRunLoopGetCurrent(), src, kCFRunLoopCommonModes);
        CGEventTapEnable(tap, true);
        printf("Dang ghi phim. Hay go tu dang bi loi, xong bam Ctrl + C.\n\n");
        CFRunLoopRun();
    }
    return 0;
}
OBJC

clang -fobjc-arc "$SRC" -framework Cocoa -o "$BIN"
"$BIN"
