#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleNextThirdWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleNextThirdWindowCalculationSpec

- (void)testFirstHorizontalThird
{
  [self assertAction:kSpectacleWindowActionNextThird
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(0.0f, 4.0f, 480.0f, 873.0f)];
}

- (void)testSecondHorizontalThird
{
  [self assertAction:kSpectacleWindowActionNextThird
            fromRect:CGRectMake(0.0f, 4.0f, 480.0f, 873.0f)
              toRect:CGRectMake(480.0f, 4.0f, 480.0f, 873.0f)];
}

- (void)testLastHorizontalThird
{
  [self assertAction:kSpectacleWindowActionNextThird
            fromRect:CGRectMake(480.0f, 4.0f, 480.0f, 873.0f)
              toRect:CGRectMake(960.0f, 4.0f, 480.0f, 873.0f)];
}

- (void)testFirstVerticalThird
{
  [self assertAction:kSpectacleWindowActionNextThird
            fromRect:CGRectMake(960.0f, 4.0f, 480.0f, 873.0f)
              toRect:CGRectMake(0.0f, 586.0f, 1440.0f, 291.0f)];
}

- (void)testSecondVerticalThird
{
  [self assertAction:kSpectacleWindowActionNextThird
            fromRect:CGRectMake(0.0f, 586.0f, 1440.0f, 291.0f)
              toRect:CGRectMake(0.0f, 295.0f, 1440.0f, 291.0f)];
}

- (void)testLastVerticalThird
{
  [self assertAction:kSpectacleWindowActionNextThird
            fromRect:CGRectMake(0.0f, 295.0f, 1440.0f, 291.0f)
              toRect:CGRectMake(0.0f, 4.0f, 1440.0f, 291.0f)];
}

@end
