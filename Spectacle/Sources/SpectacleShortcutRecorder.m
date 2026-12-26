#import "SpectacleShortcutRecorder.h"

#import <Carbon/Carbon.h>

#import "SpectacleShortcut.h"
#import "SpectacleShortcutRecorderDelegate.h"
#import "SpectacleShortcutTranslations.h"
#import "SpectacleShortcutValidation.h"

static const NSTrackingAreaOptions kTrackingAreaOptions = (NSTrackingMouseEnteredAndExited
                                                           | NSTrackingActiveInKeyWindow
                                                           | NSTrackingMouseMoved
                                                           | NSTrackingInVisibleRect
                                                           | NSTrackingEnabledDuringMouseDrag);

static const NSEventModifierFlags kCocoaModifierFlagsMask = (NSEventModifierFlagControl
                                                             | NSEventModifierFlagOption
                                                             | NSEventModifierFlagShift
                                                             | NSEventModifierFlagCommand);

static const CGFloat kBadgeSize = 16.0f;
static const CGFloat kBadgeInset = 4.0f;

@implementation SpectacleShortcutRecorder
{
  BOOL _isRecording;
  BOOL _isMouseDown;
  BOOL _isMouseAboveBadge;
  BOOL _hovered;
  BOOL _focused;
  NSTextField *_labelField;
  NSImageView *_badgeImageView;
  void *_shortcutMode;
}

+ (CGFloat)preferredWidth
{
  CGFloat width = 128;
  for (NSString *key in @[@"ShortcutRecorderLabelClickToRecord", @"ShortcutRecorderLabelEnterShortcut",
                          @"ShortcutRecorderLabelStopRecording", @"ShortcutRecorderLabelUseExisting"]) {
    NSTextField *field = [NSTextField labelWithString:NSLocalizedString(key, @"Recorder prompt")];
    field.font = [NSFont systemFontOfSize:NSFont.systemFontSize];
    width = MAX(width, ceil(field.intrinsicContentSize.width) + 2 * (kBadgeSize + 2 * kBadgeInset));
  }
  return width;
}

- (instancetype)initWithFrame:(NSRect)frame
{
  if (self = [super initWithFrame:frame]) {
    self.focusRingType = NSFocusRingTypeExterior;
    self.toolTip = NSLocalizedString(@"ShortcutRecorderHelp", @"How to edit a shortcut with the keyboard");
    self.accessibilityHelp = self.toolTip;
    self.wantsLayer = YES;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    _labelField = [NSTextField labelWithString:@""];
    _labelField.font = [NSFont systemFontOfSize:NSFont.systemFontSize];
    _labelField.alignment = NSTextAlignmentCenter;
    _labelField.lineBreakMode = NSLineBreakByTruncatingTail;
    _labelField.accessibilityElement = NO;
    _labelField.translatesAutoresizingMaskIntoConstraints = NO;
    [_labelField setContentCompressionResistancePriority:NSLayoutPriorityDefaultLow
                                          forOrientation:NSLayoutConstraintOrientationHorizontal];
    _badgeImageView = [NSImageView new];
    _badgeImageView.imageScaling = NSImageScaleProportionallyUpOrDown;
    _badgeImageView.symbolConfiguration = [NSImageSymbolConfiguration configurationWithPointSize:kBadgeSize
                                                                                         weight:NSFontWeightRegular
                                                                                          scale:NSImageSymbolScaleMedium];
    _badgeImageView.accessibilityElement = NO;
    _badgeImageView.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_labelField];
    [self addSubview:_badgeImageView];
    // The label is inset by the badge's footprint on both sides so it stays
    // optically centred in the capsule whether or not the badge is visible.
    CGFloat labelInset = kBadgeSize + kBadgeInset * 2.0f;
    [NSLayoutConstraint activateConstraints:@[
      [_labelField.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:labelInset],
      [_labelField.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-labelInset],
      [_labelField.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
      [_badgeImageView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-kBadgeInset],
      [_badgeImageView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
      [_badgeImageView.widthAnchor constraintEqualToConstant:kBadgeSize],
      [_badgeImageView.heightAnchor constraintEqualToConstant:kBadgeSize],
    ]];
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:NSZeroRect options:kTrackingAreaOptions owner:self userInfo:nil]];
    [self _updateAppearance];
  }
  return self;
}

- (NSViewCornerConfiguration *)cornerConfiguration
{
  return NSViewCornerConfiguration.capsuleCornerConfiguration;
}

- (void)viewDidChangeEffectiveCornerRadii
{
  [super viewDidChangeEffectiveCornerRadii];
  self.layer.cornerRadius = self.effectiveCornerRadii.topLeft;
}

- (BOOL)wantsUpdateLayer
{
  return YES;
}

- (void)updateLayer
{
  // Recorders sit on glass cards, so they are drawn as solid capsule wells
  // rather than as nested glass, which would blur into the card behind it.
  NSColor *fillColor = nil;
  if (_isRecording) {
    fillColor = NSColor.controlAccentColor;
  } else if (_isMouseDown && !_isMouseAboveBadge) {
    fillColor = NSColor.secondarySystemFillColor;
  } else {
    fillColor = NSColor.tertiarySystemFillColor;
  }
  self.layer.backgroundColor = fillColor.CGColor;
}

- (void)setShortcut:(SpectacleShortcut *)shortcut
{
  _shortcut = shortcut;
  [self _updateAppearance];
}

- (NSView *)hitTest:(NSPoint)point
{
  // Route every click inside the capsule to the recorder itself rather than to
  // its label or badge, which are purely presentational.
  return [self mouse:[self convertPoint:point fromView:self.superview] inRect:self.bounds] ? self : nil;
}

- (BOOL)acceptsFirstResponder
{
  return YES;
}

- (NSRect)focusRingMaskBounds
{
  return self.bounds;
}

- (void)drawFocusRingMask
{
  CGFloat radius = NSHeight(self.bounds) / 2;
  [[NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:radius yRadius:radius] fill];
}

- (BOOL)becomeFirstResponder
{
  _focused = YES;
  [self _updateAppearance];
  return YES;
}

- (BOOL)resignFirstResponder
{
  _focused = NO;
  [self _stopRecording];
  [self _updateAppearance];
  return YES;
}

- (BOOL)acceptsFirstMouse:(NSEvent *)event
{
  return YES;
}

- (void)mouseDown:(NSEvent *)event
{
  [self.window makeFirstResponder:self];
  _isMouseDown = YES;
  [self _updateAppearance];
}

- (void)mouseUp:(NSEvent *)event
{
  NSPoint locationInView = [self convertPoint:event.locationInWindow fromView:nil];
  _isMouseDown = NO;
  if ((_shortcut || _isRecording) && [self mouse:locationInView inRect:badgeRectInBounds(self.bounds)]) {
    if (_isRecording) {
      [self _stopRecording];
    } else {
      [self _clearShortcut];
    }
  } else if ([self mouse:locationInView inRect:self.bounds]) {
    [self _startRecording];
  } else {
    [self _updateAppearance];
  }
}

- (void)mouseEntered:(NSEvent *)event
{
  [self mouseMoved:event];
}

- (void)mouseMoved:(NSEvent *)event
{
  NSPoint point = [self convertPoint:event.locationInWindow fromView:nil];
  BOOL aboveBadge = [self mouse:point inRect:badgeRectInBounds(self.bounds)];
  if (_hovered && _isMouseAboveBadge == aboveBadge) {
    return;
  }
  _hovered = YES;
  _isMouseAboveBadge = aboveBadge;
  [self _updateAppearance];
}

- (void)mouseExited:(NSEvent *)event
{
  _hovered = NO;
  _isMouseAboveBadge = NO;
  [self _updateAppearance];
}

- (void)keyDown:(NSEvent *)event
{
  if (![self performKeyEquivalent:event]) {
    [super keyDown:event];
  }
}

- (BOOL)performKeyEquivalent:(NSEvent *)event
{
  if (self.window.firstResponder != self) {
    return NO;
  }
  NSEventModifierFlags modifierFlags = event.modifierFlags & kCocoaModifierFlagsMask;
  if (modifierFlags == 0 && (event.keyCode == kVK_Delete || event.keyCode == kVK_ForwardDelete) && _shortcut) {
    [self _clearShortcut];
    return YES;
  }
  if (!_isRecording && modifierFlags == 0 && (event.keyCode == kVK_Space || event.keyCode == kVK_Return)) {
    [self _startRecording];
    return YES;
  }
  if (_isRecording && event.keyCode == kVK_Escape && modifierFlags == 0) {
    [self _stopRecording];
    return YES;
  }
  NSInteger keyCode = event.keyCode;
  BOOL functionKey = ((keyCode == kVK_F1)  || (keyCode == kVK_F2)  || (keyCode == kVK_F3)  || (keyCode == kVK_F4)  ||
                      (keyCode == kVK_F5)  || (keyCode == kVK_F6)  || (keyCode == kVK_F7)  || (keyCode == kVK_F8)  ||
                      (keyCode == kVK_F9)  || (keyCode == kVK_F10) || (keyCode == kVK_F11) || (keyCode == kVK_F12) ||
                      (keyCode == kVK_F13) || (keyCode == kVK_F14) || (keyCode == kVK_F15) || (keyCode == kVK_F16) ||
                      (keyCode == kVK_F17) || (keyCode == kVK_F18) || (keyCode == kVK_F19) || (keyCode == kVK_F20));
  if (_isRecording && (functionKey || [SpectacleShortcut validCocoaModifiers:modifierFlags])) {
    SpectacleShortcut *shortcut = [[SpectacleShortcut alloc] initWithShortcutName:_shortcutName
                                                                  shortcutKeyCode:keyCode
                                                                shortcutModifiers:modifierFlags];
    NSError *error = nil;
    if ([_shortcutValidation isShortcutValid:shortcut error:&error]) {
      _shortcut = shortcut;
      [_delegate shortcutRecorder:self didReceiveNewShortcut:shortcut];
    } else {
      [[NSAlert alertWithError:error] runModal];
    }
    [self _stopRecording];
    return YES;
  }
  return NO;
}

- (void)flagsChanged:(NSEvent *)event
{
  if (!_isRecording) {
    return;
  }
  [self _updateAppearance];
}

- (void)viewWillMoveToWindow:(NSWindow *)window
{
  if (self.window) {
    [self _windowDidDeactivate:nil];
    [NSNotificationCenter.defaultCenter removeObserver:self name:nil object:self.window];
  }
  [super viewWillMoveToWindow:window];
  if (window) {
    for (NSNotificationName name in @[NSWindowDidResignKeyNotification, NSWindowWillCloseNotification]) {
      [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(_windowDidDeactivate:) name:name object:window];
    }
  }
}

- (void)_windowDidDeactivate:(NSNotification *)notification
{
  _hovered = NO;
  _isMouseAboveBadge = NO;
  _isMouseDown = NO;
  [self _stopRecording];
  [self _updateAppearance];
}

#pragma mark - Accessibility

- (BOOL)isAccessibilityElement
{
  return YES;
}

- (NSAccessibilityRole)accessibilityRole
{
  return NSAccessibilityButtonRole;
}

- (id)accessibilityValue
{
  return _labelField.stringValue;
}

- (NSArray<NSAccessibilityCustomAction *> *)accessibilityCustomActions
{
  if (!_shortcut) {
    return @[];
  }
  __weak typeof(self) weakSelf = self;
  NSString *name = NSLocalizedString(@"ShortcutRecorderClear", @"Accessibility action to clear this binding");
  return @[[[NSAccessibilityCustomAction alloc] initWithName:name handler:^BOOL{
    if (!weakSelf.shortcut) {
      return NO;
    }
    [weakSelf _clearShortcut];
    return YES;
  }]];
}

- (BOOL)accessibilityPerformPress
{
  [self.window makeFirstResponder:self];
  [self _startRecording];
  return YES;
}

#pragma mark - Private

- (void)_startRecording
{
  if (_isRecording) {
    return;
  }
  _isRecording = YES;
  _shortcutMode = PushSymbolicHotKeyMode(kHIHotKeyModeAllDisabled);
  [self _updateAppearance];
}

- (void)_stopRecording
{
  if (!_isRecording) {
    return;
  }
  if (_shortcutMode) {
    PopSymbolicHotKeyMode(_shortcutMode);
    _shortcutMode = NULL;
  }
  _isRecording = NO;
  _isMouseAboveBadge = NO;
  [self _updateAppearance];
}

- (void)_clearShortcut
{
  [self _stopRecording];
  SpectacleShortcut *previous = _shortcut;
  _shortcut = nil;
  [_delegate shortcutRecorder:self didClearExistingShortcut:previous];
  _isMouseAboveBadge = NO;
  [self _updateAppearance];
}

- (void)_updateAppearance
{
  // While recording, the capsule fills with the accent colour so the active
  // recorder is unmistakable, and its contents switch to the matching white.
  self.needsDisplay = YES;
  _labelField.stringValue = [self _label];
  _labelField.textColor = _isRecording ? NSColor.alternateSelectedControlTextColor : NSColor.labelColor;
  _badgeImageView.image = (_isRecording || _hovered || _focused) ? [self _badgeImage] : nil;
  if (_isRecording) {
    _badgeImageView.contentTintColor = [NSColor.alternateSelectedControlTextColor colorWithAlphaComponent:0.8f];
  } else if (_isMouseAboveBadge && _isMouseDown) {
    _badgeImageView.contentTintColor = NSColor.labelColor;
  } else {
    _badgeImageView.contentTintColor = NSColor.tertiaryLabelColor;
  }
}

- (NSImage *)_badgeImage
{
  if (!_isRecording && !_shortcut) {
    return nil;
  }
  NSString *symbol = (_isRecording && _shortcut) ? @"arrow.uturn.backward.circle.fill" : @"xmark.circle.fill";
  return [NSImage imageWithSystemSymbolName:symbol accessibilityDescription:nil];
}

- (NSString *)_label
{
  if (!_isRecording) {
    return _shortcut.displayString ?: NSLocalizedString(@"ShortcutRecorderLabelClickToRecord", @"Unassigned shortcut");
  }
  NSEventModifierFlags flags = NSEvent.modifierFlags & kCocoaModifierFlagsMask;
  if (flags) {
    return SpectacleTranslateModifiers(flags);
  }
  if (_isMouseAboveBadge) {
    return _shortcut ? NSLocalizedString(@"ShortcutRecorderLabelUseExisting", @"Keep the existing shortcut")
                     : NSLocalizedString(@"ShortcutRecorderLabelStopRecording", @"Cancel recording");
  }
  return NSLocalizedString(@"ShortcutRecorderLabelEnterShortcut", @"Waiting for a shortcut");
}

static NSRect badgeRectInBounds(NSRect bounds)
{
  return NSMakeRect(NSMaxX(bounds) - kBadgeSize - kBadgeInset,
                    floor(NSMidY(bounds) - kBadgeSize / 2.0f),
                    kBadgeSize,
                    kBadgeSize);
}

@end
