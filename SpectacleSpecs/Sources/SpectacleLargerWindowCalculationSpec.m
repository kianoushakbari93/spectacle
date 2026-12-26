#import "SpectacleWindowCalculationTestCase.h"

@interface SpectacleLargerWindowCalculationSpec : SpectacleWindowCalculationTestCase
@end

@implementation SpectacleLargerWindowCalculationSpec

- (void)testCenteredInTheScreen
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(360.0f, 222.0f, 720.0f, 436.0f)
              toRect:CGRectMake(345.0f, 207.0f, 750.0f, 466.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(345.0f, 207.0f, 750.0f, 466.0f)
              toRect:CGRectMake(330.0f, 192.0f, 780.0f, 496.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(330.0f, 192.0f, 780.0f, 496.0f)
              toRect:CGRectMake(315.0f, 177.0f, 810.0f, 526.0f)];
}

- (void)testAgainstTheTopEdge
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(402.0f, 441.0f, 720.0f, 436.0f)
              toRect:CGRectMake(387.0f, 411.0f, 750.0f, 466.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(387.0f, 411.0f, 750.0f, 466.0f)
              toRect:CGRectMake(372.0f, 381.0f, 780.0f, 496.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(372.0f, 381.0f, 780.0f, 496.0f)
              toRect:CGRectMake(357.0f, 351.0f, 810.0f, 526.0f)];
}

- (void)testAgainstTheBottomEdge
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(238.0f, 4.0f, 720.0f, 436.0f)
              toRect:CGRectMake(223.0f, 4.0f, 750.0f, 466.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(223.0f, 4.0f, 750.0f, 466.0f)
              toRect:CGRectMake(208.0f, 4.0f, 780.0f, 496.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(208.0f, 4.0f, 780.0f, 496.0f)
              toRect:CGRectMake(193.0f, 4.0f, 810.0f, 526.0f)];
}

- (void)testAgainstTheLeftEdge
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 250.0f, 720.0f, 436.0f)
              toRect:CGRectMake(0.0f, 235.0f, 750.0f, 466.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 235.0f, 750.0f, 466.0f)
              toRect:CGRectMake(0.0f, 220.0f, 780.0f, 496.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 220.0f, 780.0f, 496.0f)
              toRect:CGRectMake(0.0f, 205.0f, 810.0f, 526.0f)];
}

- (void)testAgainstTheRightEdge
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(720.0f, 303.0f, 720.0f, 436.0f)
              toRect:CGRectMake(690.0f, 288.0f, 750.0f, 466.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(690.0f, 288.0f, 750.0f, 466.0f)
              toRect:CGRectMake(660.0f, 273.0f, 780.0f, 496.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(660.0f, 273.0f, 780.0f, 496.0f)
              toRect:CGRectMake(630.0f, 258.0f, 810.0f, 526.0f)];
}

- (void)testAgainstTheTopAndLeftEdges
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 441.0f, 720.0f, 436.0f)
              toRect:CGRectMake(0.0f, 411.0f, 750.0f, 466.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 411.0f, 750.0f, 466.0f)
              toRect:CGRectMake(0.0f, 381.0f, 780.0f, 496.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 381.0f, 780.0f, 496.0f)
              toRect:CGRectMake(0.0f, 351.0f, 810.0f, 526.0f)];
}

- (void)testAgainstTheTopAndRightEdges
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(720.0f, 441.0f, 720.0f, 436.0f)
              toRect:CGRectMake(690.0f, 411.0f, 750.0f, 466.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(690.0f, 411.0f, 750.0f, 466.0f)
              toRect:CGRectMake(660.0f, 381.0f, 780.0f, 496.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(660.0f, 381.0f, 780.0f, 496.0f)
              toRect:CGRectMake(630.0f, 351.0f, 810.0f, 526.0f)];
}

- (void)testAgainstTheBottomAndLeftEdges
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 3.0f, 720.0f, 436.0f)
              toRect:CGRectMake(0.0f, 4.0f, 750.0f, 466.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 4.0f, 750.0f, 466.0f)
              toRect:CGRectMake(0.0f, 4.0f, 780.0f, 496.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 4.0f, 780.0f, 496.0f)
              toRect:CGRectMake(0.0f, 4.0f, 810.0f, 526.0f)];
}

- (void)testAgainstTheBottomAndRightEdges
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(720.0f, 4.0f, 720.0f, 436.0f)
              toRect:CGRectMake(690.0f, 4.0f, 750.0f, 466.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(690.0f, 4.0f, 750.0f, 466.0f)
              toRect:CGRectMake(660.0f, 4.0f, 780.0f, 496.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(660.0f, 4.0f, 780.0f, 496.0f)
              toRect:CGRectMake(630.0f, 4.0f, 810.0f, 526.0f)];
}

- (void)testAgainstTheTopAndBottomEdges
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(344.0f, 4.0f, 720.0f, 873.0f)
              toRect:CGRectMake(329.0f, 4.0f, 750.0f, 873.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(329.0f, 4.0f, 750.0f, 873.0f)
              toRect:CGRectMake(314.0f, 4.0f, 780.0f, 873.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(314.0f, 4.0f, 780.0f, 873.0f)
              toRect:CGRectMake(299.0f, 4.0f, 810.0f, 873.0f)];
}

- (void)testAgainstTheLeftAndRightEdges
{
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 285.0f, 1436.0f, 446.0f)
              toRect:CGRectMake(0.0f, 270.0f, 1440.0f, 476.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 270.0f, 1440.0f, 476.0f)
              toRect:CGRectMake(0.0f, 255.0f, 1440.0f, 506.0f)];
  [self assertAction:kSpectacleWindowActionLarger
            fromRect:CGRectMake(0.0f, 255.0f, 1440.0f, 506.0f)
              toRect:CGRectMake(0.0f, 240.0f, 1440.0f, 536.0f)];
}

@end
