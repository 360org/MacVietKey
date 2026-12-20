//
//  SecureInputFix.h
//  Decides when MacVietKey may offer "quit & reopen <app>" for a stuck Secure Event Input.
//
//  macOS sometimes reports the *frontmost* app as the Secure Input holder (the holder name follows
//  whatever window is in front). Quitting that app would be a wrong guess, so the fix is only offered
//  when the same PID kept holding Secure Input while the user was in another app.
//
//  Copyright © 2026 360 CORP & VUA HỆ THỐNG. All rights reserved.
//

#ifndef SecureInputFix_h
#define SecureInputFix_h

#define MVK_SECURE_INPUT_FIX_MIN_SECONDS 30

static inline int MVKShouldOfferSecureInputFix(int heldSeconds, int seenWhileNotFrontmost,
                                               int isRegularApp, int isSelf) {
    return heldSeconds >= MVK_SECURE_INPUT_FIX_MIN_SECONDS && seenWhileNotFrontmost && isRegularApp && !isSelf;
}

#endif /* SecureInputFix_h */
