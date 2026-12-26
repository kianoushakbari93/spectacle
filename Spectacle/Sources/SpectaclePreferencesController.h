#import <Cocoa/Cocoa.h>

#import "SpectacleShortcutRecorderDelegate.h"

@class SpectacleShortcutManager;
@class SpectacleWindowPositionManager;

@interface SpectaclePreferencesController : NSWindowController <SpectacleShortcutRecorderDelegate>

- (instancetype)initWithShortcutManager:(SpectacleShortcutManager *)shortcutManager
                  windowPositionManager:(SpectacleWindowPositionManager *)windowPositionManager;

- (void)loadRegisteredShortcuts;

@end
