#import <Carbon/Carbon.h>
#import <XCTest/XCTest.h>

#import "SpectacleDefaultShortcutHelpers.h"
#import "SpectacleRegisteredShortcutValidator.h"
#import "SpectacleShortcutManager.h"
#import "SpectacleShortcutRecorder.h"
#import "SpectaclePreferencesController.h"

@interface SpectaclePreferencesTests : XCTestCase
@end

@implementation SpectaclePreferencesTests

- (void)testOnlyOtherActionsConflictWithABinding
{
  SpectacleShortcutManager *manager = [[SpectacleShortcutManager alloc] initWithShortcutStorage:nil];
  [manager unregisterShortcuts];
  [manager manageShortcuts:SpectacleDefaultShortcutsWithAction(nil)];
  SpectacleRegisteredShortcutValidator *validator = [SpectacleRegisteredShortcutValidator new];
  SpectacleShortcut *same = [[SpectacleShortcut alloc] initWithShortcutName:@"MoveToCenter" shortcutKeyBinding:@"alt+cmd+c"];
  SpectacleShortcut *other = [[SpectacleShortcut alloc] initWithShortcutName:@"MoveToCenter" shortcutKeyBinding:@"alt+cmd+f"];
  XCTAssertTrue([validator isShortcutValid:same shortcutManager:manager]);
  XCTAssertFalse([validator isShortcutValid:other shortcutManager:manager]);
}

- (void)testKeyboardAndAccessibilityCanClearShortcuts
{
  NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 200, 40)
                                                  styleMask:NSWindowStyleMaskTitled
                                                    backing:NSBackingStoreBuffered
                                                      defer:NO];
  SpectacleShortcutRecorder *recorder = [[SpectacleShortcutRecorder alloc] initWithFrame:window.contentView.bounds];
  [window.contentView addSubview:recorder];
  recorder.shortcut = SpectacleDefaultShortcutsWithAction(nil).firstObject;
  XCTAssertTrue([window makeFirstResponder:recorder]);
  XCTAssertEqual(recorder.accessibilityCustomActions.count, 1u);
  NSEvent *delete = [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:0
                                    timestamp:0 windowNumber:window.windowNumber context:nil
                                   characters:@"\x7f" charactersIgnoringModifiers:@"\x7f" isARepeat:NO keyCode:kVK_Delete];
  XCTAssertTrue([recorder performKeyEquivalent:delete]);
  XCTAssertNil(recorder.shortcut);
  XCTAssertEqual(recorder.accessibilityCustomActions.count, 0u);

  recorder.shortcut = SpectacleDefaultShortcutsWithAction(nil).firstObject;
  NSAccessibilityCustomAction *clear = recorder.accessibilityCustomActions.firstObject;
  XCTAssertNotNil(clear.handler);
  if (clear.handler) {
    XCTAssertTrue(clear.handler());
    XCTAssertNil(recorder.shortcut);
  }
}

- (void)collectRecordersIn:(NSView *)view into:(NSMutableDictionary *)recorders
{
  if ([view isKindOfClass:SpectacleShortcutRecorder.class]) {
    SpectacleShortcutRecorder *recorder = (id)view;
    XCTAssertTrue(recorder.accessibilityLabel.length > 0);
    XCTAssertFalse(recorder.hiddenOrHasHiddenAncestor);
    recorders[recorder.shortcutName] = recorder;
  }
  for (NSView *child in view.subviews) {
    [self collectRecordersIn:child into:recorders];
  }
}

- (void)testPreferencesShowAllBindingsInAlignedPairs
{
  SpectacleShortcutManager *manager = [[SpectacleShortcutManager alloc] initWithShortcutStorage:nil];
  [manager unregisterShortcuts];
  NSArray<SpectacleShortcut *> *defaults = SpectacleDefaultShortcutsWithAction(nil);
  [manager manageShortcuts:defaults];
  SpectaclePreferencesController *controller = [[SpectaclePreferencesController alloc] initWithShortcutManager:manager
                                                                                     windowPositionManager:nil];
  [controller loadRegisteredShortcuts];
  [controller.window layoutIfNeeded];
  NSView *root = controller.window.contentView;
  NSMutableDictionary<NSString *, SpectacleShortcutRecorder *> *recorders = [NSMutableDictionary new];
  [self collectRecordersIn:root into:recorders];
  XCTAssertEqual(recorders.count, 18u);
  NSCountedSet *rows = [NSCountedSet set];
  for (SpectacleShortcut *binding in defaults) {
    SpectacleShortcutRecorder *recorder = recorders[binding.shortcutName];
    XCTAssertEqualObjects(recorder.shortcut, binding);
    NSRect rect = [recorder convertRect:recorder.bounds toView:root];
    XCTAssertTrue(NSContainsRect(root.bounds, rect));
    [rows addObject:@(NSMidY(rect))];
  }
  XCTAssertEqual(rows.count, 9u);
  for (NSNumber *y in rows) {
    XCTAssertEqual([rows countForObject:y], 2u);
  }
}

- (void)testRecordingStopsWhenTheWindowClosesAndThePreviousShortcutSurvives
{
  NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 200, 40)
                                                  styleMask:NSWindowStyleMaskTitled
                                                    backing:NSBackingStoreBuffered
                                                      defer:NO];
  window.releasedWhenClosed = NO;
  SpectacleShortcutRecorder *recorder = [[SpectacleShortcutRecorder alloc] initWithFrame:window.contentView.bounds];
  [window.contentView addSubview:recorder];
  SpectacleShortcut *original = SpectacleDefaultShortcutsWithAction(nil).firstObject;
  recorder.shortcut = original;
  XCTAssertTrue([recorder accessibilityPerformPress]);
  XCTAssertNotEqualObjects(recorder.accessibilityValue, original.displayString);
  [window close];
  XCTAssertEqualObjects(recorder.accessibilityValue, original.displayString);
}

- (void)testLocalizedRecorderPromptsFit
{
  for (NSString *key in @[@"ShortcutRecorderLabelClickToRecord", @"ShortcutRecorderLabelEnterShortcut",
                          @"ShortcutRecorderLabelStopRecording", @"ShortcutRecorderLabelUseExisting"]) {
    NSString *prompt = NSLocalizedString(key, nil);
    XCTAssertNotEqualObjects(prompt, key);
    NSTextField *label = [NSTextField labelWithString:prompt];
    label.font = [NSFont systemFontOfSize:NSFont.systemFontSize];
    XCTAssertLessThanOrEqual(label.intrinsicContentSize.width, SpectacleShortcutRecorder.preferredWidth - 48, @"%@", key);
  }
}

@end
