#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleCenterWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleCenterWindowCalculationSpec

- (void)testCentersOnCurrentDisplay
{
  [self assertAction:kSpectacleWindowActionCenter
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(438.0f, 249.0f, 564.0f, 384.0f)];
}

@end
