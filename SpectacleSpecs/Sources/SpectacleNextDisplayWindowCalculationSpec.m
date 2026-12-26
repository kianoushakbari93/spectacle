#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleNextDisplayWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleNextDisplayWindowCalculationSpec

- (void)testCentersOnNextDisplay
{
  [self assertAction:kSpectacleWindowActionNextDisplay
            fromRect:CGRectMake(165.0f, 245.0f, 564.0f, 384.0f)
              toRect:CGRectMake(1878.0f, 249.0f, 564.0f, 384.0f)];
}

@end
