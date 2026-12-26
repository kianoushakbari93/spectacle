#import "SpectacleWindowCalculationTestCase.h"

@interface SpectaclePreviousDisplayWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectaclePreviousDisplayWindowCalculationSpec

- (void)testCentersOnPreviousDisplay
{
  [self assertAction:kSpectacleWindowActionPreviousDisplay
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(1878.0f, 249.0f, 564.0f, 384.0f)];
}

@end
