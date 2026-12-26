#import <XCTest/XCTest.h>

#import "SpectacleAccessibilityElement.h"
#import "SpectacleScreenDetector.h"
#import "SpectacleStandardWindowMover.h"
#import "SpectacleWindowPositionCalculator.h"
#import "SpectacleWindowPositionManager.h"

@interface TestWindow : SpectacleAccessibilityElement
@property (nonatomic) BOOL sheet;
@property (nonatomic) BOOL dialog;
@property (nonatomic) CGRect frame;
@property (nonatomic) NSInteger writes;
@end

@implementation TestWindow
- (BOOL)isSheet { return self.sheet; }
- (BOOL)isSystemDialog { return self.dialog; }
- (CGRect)rectOfElement { return self.frame; }
- (void)setRectOfElement:(CGRect)rect
{
  self.frame = rect;
  self.writes++;
}
@end

@interface SpectacleWindowPositionManagerSpec : XCTestCase
@end

@implementation SpectacleWindowPositionManagerSpec
{
  TestWindow *_window;
  SpectacleWindowPositionManager *_manager;
  NSScreen *_screen;
  BOOL _failed;
}

- (void)setUp
{
  [super setUp];
  _window = [TestWindow new];
  _window.frame = CGRectMake(100, 100, 300, 300);
  _screen = NSScreen.screens.firstObject;
  XCTAssertNotNil(_screen);
  __weak typeof(self) weakSelf = self;
  SpectacleWindowPositionCalculator *calculator =
    [[SpectacleWindowPositionCalculator alloc] initWithErrorHandler:^(NSString *message) {
      XCTFail(@"%@", message);
    }];
  _manager = [[SpectacleWindowPositionManager alloc] initWithScreenDetector:[SpectacleScreenDetector new]
                                                  windowPositionCalculator:calculator
                                                           sharedWorkspace:nil
                                                           failureFeedback:^{
    typeof(self) strongSelf = weakSelf;
    if (strongSelf) {
      strongSelf->_failed = YES;
    }
  } windowMover:[SpectacleStandardWindowMover new]];
}

- (void)assertRejected
{
  [_manager moveFrontmostWindowElement:_window action:kSpectacleWindowActionFullscreen
                               screens:_screen ? @[_screen] : @[] mainScreen:_screen];
  XCTAssertTrue(_failed);
  XCTAssertEqual(_window.writes, 0);
}

- (void)testRejectsSheet
{
  _window.sheet = YES;
  [self assertRejected];
}

- (void)testRejectsSystemDialog
{
  _window.dialog = YES;
  [self assertRejected];
}

- (void)testRejectsMissingWindowRect
{
  _window.frame = CGRectNull;
  [self assertRejected];
}

- (void)testRejectsMissingScreen
{
  _screen = nil;
  [self assertRejected];
}

- (void)testSkipsUnchangedFrame
{
  _window.frame = [SpectacleAccessibilityElement normalizeCoordinatesOfRect:_screen.visibleFrame
                                                            frameOfScreen:_screen.frame];
  [self assertRejected];
}

- (void)testMovesAnOrdinaryWindow
{
  [_manager moveFrontmostWindowElement:_window action:kSpectacleWindowActionFullscreen
                               screens:@[_screen] mainScreen:_screen];
  XCTAssertFalse(_failed);
  XCTAssertEqual(_window.writes, 1);
  XCTAssertTrue(CGRectEqualToRect(_window.frame,
    [SpectacleAccessibilityElement normalizeCoordinatesOfRect:_screen.visibleFrame frameOfScreen:_screen.frame]));
}

@end
