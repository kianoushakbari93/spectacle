#import <Foundation/Foundation.h>

@interface SpectacleLoginItemHelper : NSObject

+ (BOOL)isEnabled;
+ (BOOL)setEnabled:(BOOL)enabled error:(NSError **)error;

@end
