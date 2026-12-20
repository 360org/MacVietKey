// Self-check for MVKShouldOfferSecureInputFix (when MacVietKey may offer "quit & reopen <app>").
// Build: clang -I Sources/MacVietKey/macOS/ModernKey tests/test_secure_input_fix.c -o /tmp/t && /tmp/t
#include <stdio.h>
#include "SecureInputFix.h"

static int n = 0, fails = 0;
static void check(const char *name, int got, int want) {
    n++;
    if (got == want) printf("[PASS] SecureInputFix %d: %s\n", n, name);
    else { fails++; printf("[FAIL] SecureInputFix %d: %s (got %d want %d)\n", n, name, got, want); }
}

int main(void) {
    int M = MVK_SECURE_INPUT_FIX_MIN_SECONDS;
    check("stuck in background long enough -> offer",            MVKShouldOfferSecureInputFix(M, 1, 1, 0), 1);
    check("well past threshold -> offer",                        MVKShouldOfferSecureInputFix(3600, 1, 1, 0), 1);
    check("one second short of threshold -> no",                 MVKShouldOfferSecureInputFix(M - 1, 1, 1, 0), 0);
    check("just started (0s) -> no",                             MVKShouldOfferSecureInputFix(0, 1, 1, 0), 0);
    check("normal password field (3s) -> no",                    MVKShouldOfferSecureInputFix(3, 1, 1, 0), 0);
    check("holder only ever frontmost (name follows window) -> no", MVKShouldOfferSecureInputFix(M * 10, 0, 1, 0), 0);
    check("not a regular app (loginwindow/agent) -> no",         MVKShouldOfferSecureInputFix(M * 10, 1, 0, 0), 0);
    check("MacVietKey itself -> never",                          MVKShouldOfferSecureInputFix(M * 10, 1, 1, 1), 0);
    check("negative seconds guard -> no",                        MVKShouldOfferSecureInputFix(-5, 1, 1, 0), 0);
    check("all conditions false -> no",                          MVKShouldOfferSecureInputFix(0, 0, 0, 1), 0);
    check("regular app, self flag only blocks -> no",            MVKShouldOfferSecureInputFix(M, 1, 1, 1), 0);
    printf("SecureInputFix %d/%d PASS\n", n - fails, n);
    return fails ? 1 : 0;
}
