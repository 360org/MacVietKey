#import <Cocoa/Cocoa.h>
#import <InputMethodKit/InputMethodKit.h>
#include "Engine.h"
extern void MacVietKeyIMInitEngine(void);
@interface MacVietKeyIMController : IMKInputController
- (BOOL)handleEvent:(NSEvent *)event client:(id)sender;
@end
// Fake text client implementing the bits the controller uses.
@interface FakeClient : NSObject
@property NSMutableString *text;
@property BOOL noCaret;
@end
@implementation FakeClient
- (instancetype)init { if ((self = [super init])) _text = [NSMutableString string]; return self; }
- (NSRange)selectedRange { return _noCaret ? NSMakeRange(NSNotFound, 0) : NSMakeRange(_text.length, 0); }
- (void)insertText:(NSString *)s replacementRange:(NSRange)r {
    if (r.location == NSNotFound) [_text appendString:s]; else [_text replaceCharactersInRange:r withString:s];
}
@end
static const char *kmap = "asdfhgzxcv\0bqweryt123465=97-80]ou[ip\nlj'k;\\,/nm.\t `";
static NSEvent *keyEv(char ch, BOOL shift) {
    int code = -1;
    for (int i = 0; i < 51; i++) if (kmap[i] == ch) { code = i; break; }
    if (ch == ' ') code = 49;
    NSString *s = [NSString stringWithFormat:@"%c", ch];
    return [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:shift ? NSEventModifierFlagShift : 0
                           timestamp:0 windowNumber:0 context:nil characters:s charactersIgnoringModifiers:s isARepeat:NO keyCode:code];
}
static NSString *typeStr(MacVietKeyIMController *c, FakeClient *cl, const char *keys) {
    for (const char *p = keys; *p; p++) {
        BOOL shift = isupper(*p);
        char k = tolower(*p);
        if (![c handleEvent:keyEv(k, shift) client:cl]) [cl.text appendFormat:@"%c", *p]; // app inserts unhandled key itself
    }
    return cl.text;
}
static int fails = 0, n = 0;
static void check(const char *name, MacVietKeyIMController *c, const char *keys, NSString *want, BOOL noCaret) {
    startNewSession();
    FakeClient *cl = [FakeClient new]; cl.noCaret = noCaret;
    NSString *got = typeStr(c, cl, keys);
    n++;
    if ([got isEqualToString:want]) printf("[PASS] IMK %d: %s -> %s\n", n, name, got.UTF8String);
    else { fails++; printf("[FAIL] IMK %d: %s -> got '%s' want '%s'\n", n, name, got.UTF8String, want.UTF8String); }
}
int main() { @autoreleasepool {
    MacVietKeyIMInitEngine();
    vInputType = 0; vCheckSpelling = 1; vUseMacro = 0; vCodeTable = 0; vSetCheckSpelling();
    MacVietKeyIMController *c = [MacVietKeyIMController alloc];
    check("Telex tieesng ", c, "tieesng ", @"tiếng ", NO);
    check("Telex vieetj ", c, "vieetj ", @"việt ", NO);
    check("dd -> đ", c, "ddi ", @"đi ", NO);
    check("uw/ow -> ươ", c, "nuwowsc ", @"nước ", NO);
    check("Uppercase Vieejt", c, "Vieejt ", @"Việt ", NO);
    check("z removes tone", c, "asz ", @"a ", NO);
    check("gox -> gõ", c, "gox ", @"gõ ", NO);
    check("No-caret client falls back safely", c, "tieesng ", @"tieesng ", YES);
    printf("IMK %d/%d PASS\n", n - fails, n);
    return fails ? 1 : 0;
}}
