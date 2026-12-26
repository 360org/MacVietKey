// In ra ký tự thật mà engine sinh cho từng chuỗi phím, dưới dạng mã Unicode.
// Dùng để so kết quả giữa Apple Silicon (arm64) và Intel (x86_64): hai bên phải giống hệt nhau.
//
//   clang++ -std=c++14 -arch arm64  tests/test_engine_output.cpp Sources/MacVietKey/engine/*.cpp \
//       -I Sources/MacVietKey/engine -o /tmp/out_arm64  && /tmp/out_arm64  > arm64.txt
//   clang++ -std=c++14 -arch x86_64 ... -o /tmp/out_x64 && /tmp/out_x64 > x64.txt
//   diff arm64.txt x64.txt
#include <cstdio>
#include <string>
#include <vector>
#include "DataType.h"
#include "Engine.h"
#include "Vietnamese.h"

int vLanguage = 1, vInputType = vTelex, vCodeTable = 0, vCheckSpelling = 1, vQuickTelex = 0,
    vUseModernOrthography = 0, vRestoreIfWrongSpelling = 0, vAllowConsonantZFWJ = 0, vAutoCapsMacro = 0,
    vQuickEndConsonant = 0, vQuickStartConsonant = 0, vUpperCaseFirstChar = 0, vUseMacro = 1, vFreeMark = 0;

static vKeyHookState *p;
static std::vector<unsigned> out;

static void emit(Uint32 d) {
    Uint32 c = (d & CHAR_CODE_MASK || d & PURE_CHARACTER_MASK) ? (d & 0xFFFF) : keyCodeToCharacter(d);
    if (c) out.push_back(c);
}

static void key(Uint16 k, bool caps = false) {
    vKeyHandleEvent(vKeyEvent::Keyboard, vKeyEventState::KeyDown, k, caps ? 1 : 0, false);
    if (p->code == vWillProcess || p->code == vRestore || p->code == vRestoreAndStartNewSession) {
        for (int i = 0; i < p->backspaceCount; i++) if (!out.empty()) out.pop_back();
        for (int i = p->newCharCount - 1; i >= 0; i--) emit(p->charData[i]);
        if (p->code != vWillProcess) { Uint16 c = keyCodeToCharacter(k | (caps ? CAPS_MASK : 0)); if (c) out.push_back(c); }
        return;
    }
    Uint16 c = keyCodeToCharacter(k | (caps ? CAPS_MASK : 0));
    if (c) out.push_back(c);
}

static void run(const char *name, const std::vector<Uint16> &keys) {
    p = (vKeyHookState *)vKeyInit();
    out.clear();
    for (Uint16 k : keys) key(k);
    printf("%-30s", name);
    for (unsigned c : out) printf(" %04X", c);
    printf("\n");
}

int main(int argc, char **argv) {
    (void)argc; (void)argv;
    printf("# arch=%s\n", sizeof(void *) == 8 ?
#if defined(__aarch64__)
        "arm64"
#elif defined(__x86_64__)
        "x86_64"
#else
        "other"
#endif
        : "32bit");

    run("theem", {KEY_T, KEY_H, KEY_E, KEY_E, KEY_M});
    run("theem+space", {KEY_T, KEY_H, KEY_E, KEY_E, KEY_M, KEY_SPACE});
    run("theefm", {KEY_T, KEY_H, KEY_E, KEY_E, KEY_F, KEY_M});
    run("theem vaof", {KEY_T, KEY_H, KEY_E, KEY_E, KEY_M, KEY_SPACE, KEY_V, KEY_A, KEY_O, KEY_F});
    run("caanf theem", {KEY_C, KEY_A, KEY_A, KEY_N, KEY_F, KEY_SPACE, KEY_T, KEY_H, KEY_E, KEY_E, KEY_M});
    run("tieesng", {KEY_T, KEY_I, KEY_E, KEY_E, KEY_N, KEY_G, KEY_S});
    run("vieetj", {KEY_V, KEY_I, KEY_E, KEY_E, KEY_T, KEY_J});
    run("ddi", {KEY_D, KEY_D, KEY_I});
    run("nuwowsc", {KEY_N, KEY_U, KEY_W, KEY_O, KEY_W, KEY_S, KEY_C});
    run("gox", {KEY_G, KEY_O, KEY_X});
    run("hoaf", {KEY_H, KEY_O, KEY_A, KEY_F});
    run("toansz", {KEY_T, KEY_O, KEY_A, KEY_N, KEY_S, KEY_Z});
    run("awn", {KEY_A, KEY_W, KEY_N});
    run("khoong", {KEY_K, KEY_H, KEY_O, KEY_O, KEY_N, KEY_G});
    run("quyeenf", {KEY_Q, KEY_U, KEY_Y, KEY_E, KEY_E, KEY_N, KEY_F});
    run("ngwoif", {KEY_N, KEY_G, KEY_W, KEY_O, KEY_I, KEY_F});
    run("bieeur", {KEY_B, KEY_I, KEY_E, KEY_E, KEY_U, KEY_R});
    run("ddoongf", {KEY_D, KEY_D, KEY_O, KEY_O, KEY_N, KEY_G, KEY_F});

    vUseModernOrthography = 1;
    run("hoaf (modern)", {KEY_H, KEY_O, KEY_A, KEY_F});
    vUseModernOrthography = 0;

    vInputType = 3; // Simple Telex
    run("theem (simple telex)", {KEY_T, KEY_H, KEY_E, KEY_E, KEY_M});
    vInputType = vVNI;
    run("the6m (VNI)", {KEY_T, KEY_H, KEY_E, KEY_6, KEY_M});
    vInputType = vTelex;

    vCodeTable = 1; run("theem (TCVN3)", {KEY_T, KEY_H, KEY_E, KEY_E, KEY_M});
    vCodeTable = 2; run("theem (VNI-Windows)", {KEY_T, KEY_H, KEY_E, KEY_E, KEY_M});
    vCodeTable = 3; run("theem (Unicode to hop)", {KEY_T, KEY_H, KEY_E, KEY_E, KEY_M});
    vCodeTable = 0;
    return 0;
}
