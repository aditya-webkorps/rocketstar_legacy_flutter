#import "FilestackFlutterPlugin.h"
#import <filestack_flutter/filestack_flutter-Swift.h>

@implementation FilestackFlutterPlugin
+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  [SwiftFilestackFlutterPlugin registerWithRegistrar:registrar];
}
@end
