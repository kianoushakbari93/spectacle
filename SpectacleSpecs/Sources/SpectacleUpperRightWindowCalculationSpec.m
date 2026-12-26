#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleUpperRightWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleUpperRightWindowCalculationSpec

- (void)testUpperRightCorner
{
  [self assertAction:kSpectacleWindowActionUpperRight
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(720.0f, 441.0f, 720.0f, 436.0f)];
}

- (void)testUpperRightTwoThirdsCorner
{
  [self assertAction:kSpectacleWindowActionUpperRight
            fromRect:CGRectMake(720.0f, 441.0f, 720.0f, 436.0f)
              toRect:CGRectMake(480.0f, 441.0f, 960.0f, 436.0f)];
}

- (void)testUpperRightOneThirdCorner
{
  [self assertAction:kSpectacleWindowActionUpperRight
            fromRect:CGRectMake(480.0f, 441.0f, 960.0f, 436.0f)
              toRect:CGRectMake(960.0f, 441.0f, 480.0f, 436.0f)];
}

@end
