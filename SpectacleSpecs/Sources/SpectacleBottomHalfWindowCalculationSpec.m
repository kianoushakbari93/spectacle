#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleBottomHalfWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleBottomHalfWindowCalculationSpec

- (void)testBottomHalf
{
  [self assertAction:kSpectacleWindowActionBottomHalf
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(0.0f, 4.0f, 1440.0f, 436.0f)];
}

- (void)testBottomTwoThirds
{
  [self assertAction:kSpectacleWindowActionBottomHalf
            fromRect:CGRectMake(0.0f, 4.0f, 1440.0f, 436.0f)
              toRect:CGRectMake(0.0f, 4.0f, 1440.0f, 582.0f)];
}

- (void)testBottomOneThird
{
  [self assertAction:kSpectacleWindowActionBottomHalf
            fromRect:CGRectMake(0.0f, 4.0f, 1440.0f, 582.0f)
              toRect:CGRectMake(0.0f, 4.0f, 1440.0f, 291.0f)];
}

@end
