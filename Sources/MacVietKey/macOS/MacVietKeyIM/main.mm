//
//  main.mm
//  MacVietKeyIM — InputMethodKit front-end for the MacVietKey engine.
//
//  Runs as a system input source (~/Library/Input Methods), so keystrokes arrive through
//  the Text Input Manager instead of a CGEventTap. Secure Event Input only blocks event taps,
//  therefore this path keeps Vietnamese typing alive while Zalo/Chrome/loginwindow hold it.
//
//  Copyright © 2026 360 CORP & VUA HỆ THỐNG. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <InputMethodKit/InputMethodKit.h>
#include "Engine.h"

// Engine configuration globals (this process has its own copy; values come from the main app's defaults).
int vLanguage = 1, vInputType = 0, vFreeMark = 0, vCodeTable = 0, vCheckSpelling = 1, vUseModernOrthography = 0,
    vQuickTelex = 0, vSwitchKeyStatus = 0, vRestoreIfWrongSpelling = 0, vFixRecommendBrowser = 0, vUseMacro = 1,
    vUseMacroInEnglishMode = 0, vAutoCapsMacro = 0, vUseSmartSwitchKey = 0, vUpperCaseFirstChar = 0,
    vTempOffSpelling = 0, vAllowConsonantZFWJ = 0, vQuickStartConsonant = 0, vQuickEndConsonant = 0,
    vRememberCode = 0, vOtherLanguage = 0;

static vKeyHookState *pData = NULL;

void MacVietKeyIMLoadSettings(void) {
    NSUserDefaults *d = [[NSUserDefaults alloc] initWithSuiteName:@"com.vuahethong.vuaoffice.macvietkey"];
    vInputType = (int)[d integerForKey:@"InputType"];
    vFreeMark = (int)[d integerForKey:@"FreeMark"];
    vCheckSpelling = (int)[d integerForKey:@"Spelling"];
    vQuickTelex = (int)[d integerForKey:@"QuickTelex"];
    vUseModernOrthography = (int)[d integerForKey:@"ModernOrthography"];
    vRestoreIfWrongSpelling = (int)[d integerForKey:@"RestoreIfInvalidWord"];
    vUseMacro = (int)[d integerForKey:@"UseMacro"];
    vAutoCapsMacro = (int)[d integerForKey:@"vAutoCapsMacro"];
    vUpperCaseFirstChar = (int)[d integerForKey:@"UpperCaseFirstChar"];
    vAllowConsonantZFWJ = (int)[d integerForKey:@"vAllowConsonantZFWJ"];
    vQuickStartConsonant = (int)[d integerForKey:@"vQuickStartConsonant"];
    vQuickEndConsonant = (int)[d integerForKey:@"vQuickEndConsonant"];
    // ponytail: IMK path emits Unicode only; legacy TCVN3/VNI code tables stay on the EventTap path.
    vCodeTable = 0;
    vSetCheckSpelling();
    NSData *macro = [d objectForKey:@"macroData"];
    initMacroMap((Byte *)macro.bytes, (int)macro.length);
}

static void AppendEngineChar(NSMutableString *out, Uint32 data) {
    unichar c;
    if (data & PURE_CHARACTER_MASK) c = (unichar)data;
    else if (!(data & CHAR_CODE_MASK)) c = keyCodeToCharacter(data);
    else c = (unichar)data;
    if (c) [out appendFormat:@"%C", c];
}

@interface MacVietKeyIMController : IMKInputController
@end

@implementation MacVietKeyIMController

- (NSUInteger)recognizedEvents:(id)sender {
    return NSEventMaskKeyDown | NSEventMaskLeftMouseDown | NSEventMaskRightMouseDown;
}

- (void)activateServer:(id)sender {
    NSLog(@"[MacVietKeyIM] activateServer client=%@", [sender bundleIdentifier]);
    MacVietKeyIMLoadSettings();
    startNewSession();
}
- (void)deactivateServer:(id)sender { startNewSession(); }
- (void)commitComposition:(id)sender { startNewSession(); }

- (BOOL)handleEvent:(NSEvent *)event client:(id)sender {
    if (event.type == NSEventTypeLeftMouseDown || event.type == NSEventTypeRightMouseDown) {
        vKeyHandleEvent(vKeyEvent::Mouse, vKeyEventState::MouseDown, 0);
        return NO;
    }
    if (event.type != NSEventTypeKeyDown) return NO;

    NSEventModifierFlags f = event.modifierFlags;
    bool otherControl = (f & (NSEventModifierFlagCommand | NSEventModifierFlagControl | NSEventModifierFlagOption |
                              NSEventModifierFlagFunction | NSEventModifierFlagNumericPad | NSEventModifierFlagHelp)) != 0;
    Uint16 keyCode = event.keyCode;
    Uint8 caps = (f & NSEventModifierFlagShift) ? 1 : ((f & NSEventModifierFlagCapsLock) ? 2 : 0);

    vKeyHandleEvent(vKeyEvent::Keyboard, vKeyEventState::KeyDown, keyCode, caps, otherControl);
    NSLog(@"[MacVietKeyIM] key=%d code=%d bs=%d new=%d", keyCode, pData->code, pData->backspaceCount, pData->newCharCount);
    if (pData->code == vDoNothing) return NO;

    BOOL isMacro = pData->code == vReplaceMaro;
    BOOL isRestore = pData->code == vRestore || pData->code == vRestoreAndStartNewSession;
    NSMutableString *out = [NSMutableString string];
    if (isMacro) {
        for (Uint32 c : pData->macroData) AppendEngineChar(out, c);
    } else {
        for (int i = pData->newCharCount - 1; i >= 0; i--) AppendEngineChar(out, pData->charData[i]);
    }
    BOOL passKeyToApp = NO;
    if (isMacro || isRestore) {
        unichar k = keyCodeToCharacter(keyCode | (caps ? CAPS_MASK : 0));
        if (k) [out appendFormat:@"%C", k];
        else passKeyToApp = YES; // Enter/Tab/arrows still reach the app after the word is fixed
    }

    NSRange rep = NSMakeRange(NSNotFound, NSNotFound);
    NSInteger bs = pData->backspaceCount;
    if (bs > 0) {
        NSRange sel = [sender selectedRange];
        if (sel.location == NSNotFound || sel.location < (NSUInteger)bs) {
            // ponytail: client can't report its caret; degrade to plain typing instead of corrupting text.
            startNewSession();
            return NO;
        }
        rep = NSMakeRange(sel.location - bs, bs);
    }
    if (pData->code == vRestoreAndStartNewSession) startNewSession();
    if (out.length > 0) [sender insertText:out replacementRange:rep];
    return !passKeyToApp;
}

@end

void MacVietKeyIMInitEngine(void) {
    pData = (vKeyHookState *)vKeyInit();
    MacVietKeyIMLoadSettings();
}

#ifndef MVK_IMK_TEST
int main(int argc, const char *argv[]) {
    @autoreleasepool {
        MacVietKeyIMInitEngine();
        NSBundle *b = [NSBundle mainBundle];
        static IMKServer *server;
        server = [[IMKServer alloc] initWithName:[b objectForInfoDictionaryKey:@"InputMethodConnectionName"]
                                bundleIdentifier:b.bundleIdentifier];
        NSLog(@"[MacVietKeyIM] server started name=%@ bundle=%@ ok=%d",
              [b objectForInfoDictionaryKey:@"InputMethodConnectionName"], b.bundleIdentifier, server != nil);
        [NSApplication sharedApplication];
        [NSApp run];
    }
    return 0;
}
#endif
