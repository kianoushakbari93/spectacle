#import <XCTest/XCTest.h>

#import "SpectacleWindowAction.h"

@interface SpectacleWindowCalculationTestCase : XCTestCase

- (void)assertAction:(SpectacleWindowAction *)action fromRect:(CGRect)start toRect:(CGRect)expected;

@end
