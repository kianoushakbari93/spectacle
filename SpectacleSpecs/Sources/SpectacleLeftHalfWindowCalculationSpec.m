#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleLeftHalfWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleLeftHalfWindowCalculationSpec

- (void)testLeftHalf
{
  [self assertAction:kSpectacleWindowActionLeftHalf
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(0.0f, 4.0f, 720.0f, 873.0f)];
}

- (void)testLeftTwoThirds
{
  [self assertAction:kSpectacleWindowActionLeftHalf
            fromRect:CGRectMake(0.0f, 4.0f, 720.0f, 873.0f)
              toRect:CGRectMake(0.0f, 4.0f, 960.0f, 873.0f)];
}

- (void)testLeftOneThird
{
  [self assertAction:kSpectacleWindowActionLeftHalf
            fromRect:CGRectMake(0.0f, 4.0f, 960.0f, 873.0f)
              toRect:CGRectMake(0.0f, 4.0f, 480.0f, 873.0f)];
}

@end
