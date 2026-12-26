#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleTopHalfWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleTopHalfWindowCalculationSpec

- (void)testTopHalf
{
  [self assertAction:kSpectacleWindowActionTopHalf
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(0.0f, 441.0f, 1440.0f, 436.0f)];
}

- (void)testTopTwoThirds
{
  [self assertAction:kSpectacleWindowActionTopHalf
            fromRect:CGRectMake(0.0f, 441.0f, 1440.0f, 436.0f)
              toRect:CGRectMake(0.0f, 295.0f, 1440.0f, 582.0f)];
}

- (void)testTopOneThird
{
  [self assertAction:kSpectacleWindowActionTopHalf
            fromRect:CGRectMake(0.0f, 295.0f, 1440.0f, 582.0f)
              toRect:CGRectMake(0.0f, 586.0f, 1440.0f, 291.0f)];
}

@end
