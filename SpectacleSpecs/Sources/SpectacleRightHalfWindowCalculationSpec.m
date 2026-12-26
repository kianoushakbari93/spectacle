#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleRightHalfWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleRightHalfWindowCalculationSpec

- (void)testRightHalf
{
  [self assertAction:kSpectacleWindowActionRightHalf
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(720.0f, 4.0f, 720.0f, 873.0f)];
}

- (void)testRightTwoThirds
{
  [self assertAction:kSpectacleWindowActionRightHalf
            fromRect:CGRectMake(720.0f, 4.0f, 720.0f, 873.0f)
              toRect:CGRectMake(480.0f, 4.0f, 960.0f, 873.0f)];
}

- (void)testRightOneThird
{
  [self assertAction:kSpectacleWindowActionRightHalf
            fromRect:CGRectMake(480.0f, 4.0f, 960.0f, 873.0f)
              toRect:CGRectMake(960.0f, 4.0f, 480.0f, 873.0f)];
}

@end
