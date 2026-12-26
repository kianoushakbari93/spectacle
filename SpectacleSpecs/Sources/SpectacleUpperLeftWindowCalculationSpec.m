#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleUpperLeftWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleUpperLeftWindowCalculationSpec

- (void)testUpperLeftCorner
{
  [self assertAction:kSpectacleWindowActionUpperLeft
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(0.0f, 441.0f, 720.0f, 436.0f)];
}

- (void)testUpperLeftTwoThirdsCorner
{
  [self assertAction:kSpectacleWindowActionUpperLeft
            fromRect:CGRectMake(0.0f, 441.0f, 720.0f, 436.0f)
              toRect:CGRectMake(0.0f, 441.0f, 960.0f, 436.0f)];
}

- (void)testUpperLeftOneThirdCorner
{
  [self assertAction:kSpectacleWindowActionUpperLeft
            fromRect:CGRectMake(0.0f, 441.0f, 960.0f, 436.0f)
              toRect:CGRectMake(0.0f, 441.0f, 480.0f, 436.0f)];
}

@end
