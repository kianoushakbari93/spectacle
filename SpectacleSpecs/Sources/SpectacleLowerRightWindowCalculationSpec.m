#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleLowerRightWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleLowerRightWindowCalculationSpec

- (void)testLowerRightCorner
{
  [self assertAction:kSpectacleWindowActionLowerRight
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(720.0f, 4.0f, 720.0f, 436.0f)];
}

@end
