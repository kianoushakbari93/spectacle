#import "SpectaclePreferencesSectionView.h"

static NSImageView *sectionSymbol(NSString *name)
{
  NSImageView *icon = [NSImageView imageViewWithImage:[NSImage imageWithSystemSymbolName:name accessibilityDescription:nil]];
  icon.symbolConfiguration = [NSImageSymbolConfiguration configurationWithPointSize:14 weight:NSFontWeightMedium];
  icon.contentTintColor = NSColor.controlAccentColor;
  icon.accessibilityElement = NO;
  [icon.widthAnchor constraintEqualToConstant:20].active = YES;
  [icon.heightAnchor constraintEqualToConstant:20].active = YES;
  return icon;
}

static NSStackView *shortcutRow(NSString *label, NSView *control, NSString *symbol)
{
  control.accessibilityLabel = label;
  NSTextField *field = [NSTextField labelWithString:label];
  [field setContentCompressionResistancePriority:NSLayoutPriorityRequired forOrientation:NSLayoutConstraintOrientationHorizontal];
  NSStackView *row = [NSStackView stackViewWithViews:@[field, [NSView new], control]];
  row.alignment = NSLayoutAttributeCenterY;
  row.spacing = 6;
  if (symbol) {
    [row insertArrangedSubview:sectionSymbol(symbol) atIndex:0];
  }
  return row;
}

@implementation SpectaclePreferencesSectionView

- (instancetype)initWithTitle:(NSString *)title
                       symbol:(NSString *)symbol
                       labels:(NSArray<NSString *> *)labels
                     controls:(NSArray<NSView *> *)controls
{
  if (self = [super initWithFrame:NSZeroRect]) {
    NSTextField *heading = [NSTextField labelWithString:title];
    heading.font = [NSFont preferredFontForTextStyle:NSFontTextStyleHeadline options:@{}];
    NSStackView *header = [NSStackView stackViewWithViews:@[sectionSymbol(symbol), heading]];
    header.alignment = NSLayoutAttributeCenterY;
    header.spacing = 6;
    NSStackView *stack = [NSStackView stackViewWithViews:@[header]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeLeading;
    stack.spacing = 8;
    [stack setCustomSpacing:6 afterView:header];
    stack.edgeInsets = NSEdgeInsetsMake(10, 16, 14, 16);
    [labels enumerateObjectsUsingBlock:^(NSString *label, NSUInteger index, BOOL *stop) {
      NSStackView *row = shortcutRow(label, controls[index], nil);
      [stack addArrangedSubview:row];
      [row.trailingAnchor constraintEqualToAnchor:stack.trailingAnchor constant:-16].active = YES;
    }];
    [self configureGroup:title content:stack];
  }
  return self;
}

- (instancetype)initWithHistoryTitle:(NSString *)title
                              labels:(NSArray<NSString *> *)labels
                            controls:(NSArray<NSView *> *)controls
{
  if (self = [super initWithFrame:NSZeroRect]) {
    NSStackView *history = [NSStackView stackViewWithViews:@[
      shortcutRow(labels[0], controls[0], @"arrow.uturn.left"),
      shortcutRow(labels[1], controls[1], @"arrow.uturn.right"),
    ]];
    history.distribution = NSStackViewDistributionFillEqually;
    // Across the shared card, keep both recorder edges aligned with the columns above.
    history.spacing = 16 + 12 + 16;
    [history.heightAnchor constraintEqualToConstant:48].active = YES;
    history.edgeInsets = NSEdgeInsetsMake(12, 16, 12, 16);
    [self configureGroup:title content:history];
  }
  return self;
}

- (void)configureGroup:(NSString *)title content:(NSView *)content
{
  self.contentView = content;
  self.accessibilityElement = YES;
  self.accessibilityRole = NSAccessibilityGroupRole;
  self.accessibilityLabel = title;
}

- (NSViewCornerConfiguration *)cornerConfiguration
{
  return [NSViewCornerConfiguration configurationWithUniformRadius:
          [NSViewCornerRadius containerConcentricRadiusWithMinimum:18]];
}

@end
