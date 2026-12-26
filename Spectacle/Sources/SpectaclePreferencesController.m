#import "SpectaclePreferencesController.h"

#import "SpectacleAccessibilityElement.h"
#import "SpectacleDefaultShortcutHelpers.h"
#import "SpectacleLoginItemHelper.h"
#import "SpectaclePreferencesSectionView.h"
#import "SpectacleRegisteredShortcutValidator.h"
#import "SpectacleShortcut.h"
#import "SpectacleShortcutManager.h"
#import "SpectacleShortcutRecorder.h"
#import "SpectacleShortcutValidation.h"
#import "SpectacleUtilities.h"
#import "SpectacleWindowPositionManager.h"

static const CGFloat kWindowMargin = 20.0f;
static const CGFloat kSectionSpacing = 12;

static NSStackView *pairedSections(NSView *left, NSView *right)
{
  NSStackView *pair = [NSStackView stackViewWithViews:@[left, right]];
  pair.distribution = NSStackViewDistributionFillEqually;
  pair.spacing = kSectionSpacing;
  [left.heightAnchor constraintEqualToAnchor:right.heightAnchor].active = YES;
  return pair;
}

@implementation SpectaclePreferencesController
{
  SpectacleShortcutManager *_shortcutManager;
  SpectacleWindowPositionManager *_windowPositionManager;
  NSMutableDictionary<NSString *, SpectacleShortcutRecorder *> *_shortcutRecorders;
  CGFloat _recorderWidth;
  NSButton *_loginItemCheckbox;
  NSButton *_menuBarCheckbox;
}

- (instancetype)initWithShortcutManager:(SpectacleShortcutManager *)shortcutManager
                  windowPositionManager:(SpectacleWindowPositionManager *)windowPositionManager
{
  if (self = [super initWithWindow:nil]) {
    _shortcutManager = shortcutManager;
    _windowPositionManager = windowPositionManager;
    _shortcutRecorders = [NSMutableDictionary new];
    _recorderWidth = SpectacleShortcutRecorder.preferredWidth;
    self.window = [self _makeWindow];
    NSNotificationCenter *notificationCenter = [NSNotificationCenter defaultCenter];
    [notificationCenter addObserver:self selector:@selector(_refreshLoginItem:)
                               name:NSWindowDidBecomeKeyNotification object:self.window];
    [notificationCenter addObserver:self
                           selector:@selector(loadRegisteredShortcuts)
                               name:@"SpectacleShortcutChangedNotification"
                             object:nil];
    [notificationCenter addObserver:self
                           selector:@selector(loadRegisteredShortcuts)
                               name:@"SpectacleRestoreDefaultShortcutsNotification"
                             object:nil];
  }
  return self;
}

- (void)showWindow:(id)sender
{
  // Shortcuts are registered after this controller is created, and login item
  // state can change in System Settings while the window is closed.
  [self loadRegisteredShortcuts];
  [self _refreshLoginItem:nil];
  [super showWindow:sender];
}

- (void)shortcutRecorder:(SpectacleShortcutRecorder *)shortcutRecorder
   didReceiveNewShortcut:(SpectacleShortcut *)shortcut
{
  [_shortcutManager updateShortcut:[shortcut copyWithShortcutAction:[self _shortcutAction]]];
  [[NSNotificationCenter defaultCenter] postNotificationName:@"SpectacleShortcutChangedNotification" object:self];
}

- (void)shortcutRecorder:(SpectacleShortcutRecorder *)shortcutRecorder
didClearExistingShortcut:(SpectacleShortcut *)shortcut
{
  [_shortcutManager clearShortcut:shortcut];
  [[NSNotificationCenter defaultCenter] postNotificationName:@"SpectacleShortcutChangedNotification" object:self];
}

- (void)loadRegisteredShortcuts
{
  SpectacleShortcutValidation *validation = [[SpectacleShortcutValidation alloc]
    initWithShortcutManager:_shortcutManager validators:@[[SpectacleRegisteredShortcutValidator new]]];
  for (NSString *shortcutName in _shortcutRecorders) {
    SpectacleShortcutRecorder *shortcutRecorder = _shortcutRecorders[shortcutName];
    SpectacleShortcut *shortcut = [_shortcutManager shortcutForShortcutName:shortcutName];
    shortcutRecorder.shortcutName = shortcutName;
    shortcutRecorder.shortcut = shortcut;
    shortcutRecorder.delegate = self;
    shortcutRecorder.shortcutValidation = validation;
  }
}

- (void)dealloc
{
  [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - Actions

- (SpectacleShortcutAction)_shortcutAction
{
  SpectacleWindowPositionManager *manager = _windowPositionManager;
  return ^(SpectacleShortcut *shortcut) {
    [manager moveFrontmostWindowElement:SpectacleAccessibilityElement.frontmostWindowElement
                                  action:shortcut.windowAction];
  };
}

- (void)_restoreDefaults:(id)sender
{
  [SpectacleUtilities displayRestoreDefaultsAlertWithConfirmationCallback:^() {
    NSArray<SpectacleShortcut *> *shortcuts = SpectacleDefaultShortcutsWithAction([self _shortcutAction]);
    [self->_shortcutManager updateShortcuts:shortcuts];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"SpectacleRestoreDefaultShortcutsNotification"
                                                        object:self];
  }];
}

- (void)_refreshLoginItem:(NSNotification *)notification
{
  _loginItemCheckbox.state = SpectacleLoginItemHelper.isEnabled ? NSControlStateValueOn : NSControlStateValueOff;
}

- (void)_toggleLoginItem:(NSButton *)sender
{
  BOOL requested = sender.state == NSControlStateValueOn;
  NSError *error = nil;
  BOOL success = [SpectacleLoginItemHelper setEnabled:requested error:&error];
  [self _refreshLoginItem:nil];
  if (!success || sender.state != (requested ? NSControlStateValueOn : NSControlStateValueOff)) {
    NSAlert *alert = [NSAlert new];
    alert.messageText = NSLocalizedString(@"LoginItemUpdateFailed", @"Login setting change failed");
    alert.informativeText = error.localizedDescription ?: NSLocalizedString(@"LoginItemApproval", @"Login item needs approval");
    [alert beginSheetModalForWindow:self.window completionHandler:nil];
  }
}

- (void)_toggleStatusItem:(NSButton *)sender
{
  NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
  BOOL enabled = sender.state == NSControlStateValueOn;
  if (!enabled && ![defaults boolForKey:@"BackgroundAlertSuppressed"]) {
    [SpectacleUtilities displayRunningInBackgroundAlertWithCallback:^(BOOL confirmed, BOOL suppressed) {
      if (!confirmed) {
        sender.state = NSControlStateValueOn;
      } else {
        [defaults setBool:suppressed forKey:@"BackgroundAlertSuppressed"];
      }
    }];
    if (sender.state == NSControlStateValueOn) {
      return;
    }
  }
  [defaults setBool:enabled forKey:@"StatusItemEnabled"];
  NSString *name = enabled ? @"SpectacleStatusItemEnabledNotification" : @"SpectacleStatusItemDisabledNotification";
  [NSNotificationCenter.defaultCenter postNotificationName:name object:self];
}

#pragma mark - Window construction

- (NSView *)_section:(NSString *)title symbol:(NSString *)symbol actions:(NSArray<NSString *> *)actions
{
  NSMutableArray *controls = [NSMutableArray new];
  NSMutableArray *labels = [NSMutableArray new];
  for (NSString *action in actions) {
    SpectacleShortcutRecorder *recorder = [SpectacleShortcutRecorder new];
    recorder.translatesAutoresizingMaskIntoConstraints = NO;
    [recorder.widthAnchor constraintEqualToConstant:_recorderWidth].active = YES;
    [recorder.heightAnchor constraintEqualToConstant:24].active = YES;
    _shortcutRecorders[action] = recorder;
    [controls addObject:recorder];
    NSString *key = [@"PreferencesShortcutLabel" stringByAppendingString:action];
    [labels addObject:NSLocalizedString(key, @"Shortcut label")];
  }
  if (!symbol) {
    return [[SpectaclePreferencesSectionView alloc] initWithHistoryTitle:title labels:labels controls:controls];
  }
  return [[SpectaclePreferencesSectionView alloc] initWithTitle:title symbol:symbol labels:labels controls:controls];
}

- (NSWindow *)_makeWindow
{
  NSView *position = [self _section:NSLocalizedString(@"PreferencesSectionTitlePosition", @"Position")
                             symbol:@"macwindow" actions:@[@"MoveToCenter", @"MoveToFullscreen"]];
  NSView *resize = [self _section:NSLocalizedString(@"PreferencesSectionTitleResize", @"Resize")
                           symbol:@"arrow.up.left.and.arrow.down.right" actions:@[@"MakeLarger", @"MakeSmaller"]];
  NSView *halves = [self _section:NSLocalizedString(@"PreferencesSectionTitleHalves", @"Halves")
                           symbol:@"rectangle.split.2x1"
                          actions:@[@"MoveToLeftHalf", @"MoveToRightHalf", @"MoveToTopHalf", @"MoveToBottomHalf"]];
  NSView *corners = [self _section:NSLocalizedString(@"PreferencesSectionTitleCorners", @"Corners")
                            symbol:@"rectangle.split.2x2"
                           actions:@[@"MoveToUpperLeft", @"MoveToUpperRight", @"MoveToLowerLeft", @"MoveToLowerRight"]];
  NSView *thirds = [self _section:NSLocalizedString(@"PreferencesSectionTitleThirds", @"Thirds")
                           symbol:@"rectangle.split.3x1" actions:@[@"MoveToNextThird", @"MoveToPreviousThird"]];
  NSView *displays = [self _section:NSLocalizedString(@"PreferencesSectionTitleDisplays", @"Displays")
                             symbol:@"display.2" actions:@[@"MoveToNextDisplay", @"MoveToPreviousDisplay"]];
  NSView *history = [self _section:NSLocalizedString(@"PreferencesSectionTitleHistory", @"History")
                            symbol:nil actions:@[@"UndoLastMove", @"RedoLastMove"]];

  NSArray *rows = @[pairedSections(position, resize), pairedSections(halves, corners),
                    pairedSections(thirds, displays), history];
  NSStackView *columnsView = [NSStackView stackViewWithViews:rows];
  columnsView.orientation = NSUserInterfaceLayoutOrientationVertical;
  columnsView.spacing = kSectionSpacing;
  [columnsView.widthAnchor constraintGreaterThanOrEqualToConstant:612].active = YES;
  for (NSView *row in rows) {
    [row.widthAnchor constraintEqualToAnchor:columnsView.widthAnchor].active = YES;
  }

  NSView *modifierLegendView = [self _makeModifierLegendView];
  NSView *footerView = [self _makeFooterView];

  NSBox *separator = [NSBox new];
  separator.boxType = NSBoxSeparator;
  NSView *containerContentView = [NSView new];
  for (NSView *view in @[columnsView, modifierLegendView, separator, footerView]) {
    view.translatesAutoresizingMaskIntoConstraints = NO;
    [containerContentView addSubview:view];
  }
  // A single glass container batches every glass surface in the window into
  // one rendering pass. Its zero spacing keeps neighbouring cards from merging.
  NSGlassEffectContainerView *glassContainerView = [NSGlassEffectContainerView new];
  glassContainerView.contentView = containerContentView;

  NSWindow *window = [[NSWindow alloc] initWithContentRect:NSZeroRect
                                                 styleMask:(NSWindowStyleMaskTitled
                                                            | NSWindowStyleMaskClosable
                                                            | NSWindowStyleMaskMiniaturizable
                                                            | NSWindowStyleMaskFullSizeContentView)
                                                   backing:NSBackingStoreBuffered
                                                     defer:YES];
  window.releasedWhenClosed = NO;
  window.titlebarAppearsTransparent = YES;
  window.title = NSLocalizedString(@"PreferencesTitle", @"Preferences window title");
  window.contentView = glassContainerView;
  NSLayoutGuide *safeArea = glassContainerView.safeAreaLayoutGuide;
  [NSLayoutConstraint activateConstraints:@[
    [columnsView.topAnchor constraintEqualToAnchor:safeArea.topAnchor constant:10],
    [columnsView.leadingAnchor constraintEqualToAnchor:containerContentView.leadingAnchor constant:kWindowMargin],
    [columnsView.trailingAnchor constraintEqualToAnchor:containerContentView.trailingAnchor constant:-kWindowMargin],
    [modifierLegendView.topAnchor constraintEqualToAnchor:columnsView.bottomAnchor constant:14],
    [modifierLegendView.centerXAnchor constraintEqualToAnchor:containerContentView.centerXAnchor],
    [separator.topAnchor constraintEqualToAnchor:modifierLegendView.bottomAnchor constant:12],
    [separator.leadingAnchor constraintEqualToAnchor:columnsView.leadingAnchor],
    [separator.trailingAnchor constraintEqualToAnchor:columnsView.trailingAnchor],
    [footerView.topAnchor constraintEqualToAnchor:separator.bottomAnchor constant:16],
    [footerView.leadingAnchor constraintEqualToAnchor:containerContentView.leadingAnchor constant:kWindowMargin],
    [footerView.trailingAnchor constraintEqualToAnchor:containerContentView.trailingAnchor constant:-kWindowMargin],
    [footerView.bottomAnchor constraintEqualToAnchor:containerContentView.bottomAnchor constant:-kWindowMargin],
  ]];
  [window setContentSize:glassContainerView.fittingSize];
  [window center];
  return window;
}

- (NSView *)_makeModifierLegendView
{
  NSArray<NSArray<NSString *> *> *modifiers = @[
    @[@"control", NSLocalizedString(@"PreferencesModifierLabelControl", @"The preferences window modifier key legend label for the Control key")],
    @[@"option", NSLocalizedString(@"PreferencesModifierLabelOption", @"The preferences window modifier key legend label for the Option key")],
    @[@"shift", NSLocalizedString(@"PreferencesModifierLabelShift", @"The preferences window modifier key legend label for the Shift key")],
    @[@"command", NSLocalizedString(@"PreferencesModifierLabelCommand", @"The preferences window modifier key legend label for the Command key")],
  ];
  NSFont *font = [NSFont systemFontOfSize:NSFont.systemFontSize];
  NSMutableArray<NSView *> *items = [NSMutableArray new];
  for (NSArray<NSString *> *modifier in modifiers) {
    NSImageView *symbolView = [NSImageView imageViewWithImage:[NSImage imageWithSystemSymbolName:modifier.firstObject
                                                                        accessibilityDescription:nil]];
    symbolView.symbolConfiguration = [NSImageSymbolConfiguration configurationWithPointSize:font.pointSize
                                                                                    weight:NSFontWeightMedium];
    symbolView.contentTintColor = NSColor.secondaryLabelColor;
    NSTextField *nameField = [NSTextField labelWithString:modifier.lastObject];
    nameField.font = font;
    nameField.textColor = NSColor.secondaryLabelColor;
    NSStackView *item = [NSStackView stackViewWithViews:@[symbolView, nameField]];
    item.spacing = 5.0f;
    [items addObject:item];
  }
  NSStackView *legendView = [NSStackView stackViewWithViews:items];
  legendView.spacing = 24.0f;
  return legendView;
}

- (NSView *)_makeFooterView
{
  _loginItemCheckbox = [NSButton checkboxWithTitle:NSLocalizedString(@"PreferencesCheckboxTitleLaunchAtLogin", @"The preferences window checkbox that launches Spectacle at login")
                                            target:self
                                            action:@selector(_toggleLoginItem:)];

  _menuBarCheckbox = [NSButton checkboxWithTitle:NSLocalizedString(@"PreferencesShowInMenuBar", @"Show the menu bar icon")
                                          target:self action:@selector(_toggleStatusItem:)];
  _menuBarCheckbox.state = [NSUserDefaults.standardUserDefaults boolForKey:@"StatusItemEnabled"]
    ? NSControlStateValueOn : NSControlStateValueOff;
  NSButton *restore = [NSButton buttonWithTitle:NSLocalizedString(@"PreferencesButtonTitleRestoreDefaults", @"Restore shortcuts")
                                        target:self action:@selector(_restoreDefaults:)];
  restore.bezelStyle = NSBezelStyleGlass;
  restore.borderShape = NSControlBorderShapeCapsule;

  NSStackView *footer = [NSStackView stackViewWithViews:@[_loginItemCheckbox, _menuBarCheckbox, [NSView new], restore]];
  footer.alignment = NSLayoutAttributeCenterY;
  footer.spacing = 14;
  [footer setCustomSpacing:28 afterView:_loginItemCheckbox];
  return footer;
}

@end
