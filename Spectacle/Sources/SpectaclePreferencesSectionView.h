#import <Cocoa/Cocoa.h>

#import "SpectacleMacros.h"

@interface SpectaclePreferencesSectionView : NSGlassEffectView

- (instancetype)initWithTitle:(NSString *)title
                       symbol:(NSString *)symbol
                       labels:(NSArray<NSString *> *)labels
                     controls:(NSArray<NSView *> *)controls;

- (instancetype)initWithHistoryTitle:(NSString *)title
                              labels:(NSArray<NSString *> *)labels
                            controls:(NSArray<NSView *> *)controls;

SPECTACLE_INIT_AND_NEW_UNAVAILABLE

@end
