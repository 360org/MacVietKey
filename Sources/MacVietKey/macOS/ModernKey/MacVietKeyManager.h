//
//  MacVietKeyManager.h
//  ModernKey
//
//  Created by Tuyen on 1/27/19.
//  Copyright © 2019 360 CORP & VUA HỆ THỐNG. All rights reserved.
//

#ifndef MacVietKeyManager_h
#define MacVietKeyManager_h

#import <Cocoa/Cocoa.h>

typedef void (^CheckNewVersionCallback)(void);

@interface MacVietKeyManager : NSObject
+(BOOL)isInited;
+(BOOL)initEventTap;
+(BOOL)stopEventTap;
+(BOOL)recreateEventTap;
+(void)reenableEventTap;
+(void)handleEventTapDisabled:(CGEventType)type;
+(BOOL)isEventTapEnabled;
+(NSString*)currentSecureInputAppName;
+(void)startWatchdog;
+(void)recordAppActivation:(NSString*)name;
+(NSArray<NSString*>*)recentAppActivations;
+(void)logSecureInputTransition:(NSString*)message;
+(void)stopWatchdog;

// IMK mode (MacVietKeyIM input source, unaffected by Secure Event Input)
+(BOOL)installIMKIfNeeded;
+(BOOL)setIMKModeEnabled:(BOOL)enabled;
+(BOOL)isIMKModeActive;

+(NSArray*)getTableCodes;

+(NSString*)getBuildDate;
+(void)showMessage:(NSWindow*)window message:(NSString*)msg subMsg:(NSString*)subMsg;

+(BOOL)quickConvert;

+(void)checkNewVersion:(NSWindow*)parent callbackFunc:(CheckNewVersionCallback) callback;
@end

#endif /* MacVietKeyManager_h */
