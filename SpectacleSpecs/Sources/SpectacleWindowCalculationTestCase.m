#import "SpectacleWindowCalculationTestCase.h"

#import "SpectacleWindowPositionCalculationResult.h"
#import "SpectacleWindowPositionCalculator.h"

@implementation SpectacleWindowCalculationTestCase

- (void)assertAction:(SpectacleWindowAction *)action fromRect:(CGRect)start toRect:(CGRect)expected
{
  SpectacleWindowPositionCalculator *calculator =
    [[SpectacleWindowPositionCalculator alloc] initWithErrorHandler:^(NSString *message) {
      XCTFail(@"%@", message);
    }];
  CGRect source = CGRectMake(0, 4, 1440, 873);
  CGRect destination = SpectacleIsMovingToDisplayWindowAction(action) ? CGRectOffset(source, 1440, 0) : source;
  SpectacleWindowPositionCalculationResult *result = [calculator calculateWindowRect:start
                                                        visibleFrameOfSourceScreen:source
                                                   visibleFrameOfDestinationScreen:destination
                                                                            action:action];
  XCTAssertEqualObjects(result.action, action);
  XCTAssertTrue(CGRectEqualToRect(result.windowRect, expected), @"%@ from %@ expected %@, got %@",
                action, NSStringFromRect(start), NSStringFromRect(expected), NSStringFromRect(result.windowRect));
}

@end
