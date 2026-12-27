#import "../include/SafeESP.h"
#import <QuartzCore/QuartzCore.h>

@interface SafeESPView : UIView
@property(nonatomic, strong) NSMutableArray<CAShapeLayer *> *boxLayers;
@property(nonatomic, strong) NSMutableArray<CATextLayer *> *labelLayers;
@property(nonatomic, copy) NSArray<NSValue *> *targetRects;
@property(nonatomic, copy) NSArray<NSString *> *targetLabels;
- (void)updateWithRects:(NSArray<NSValue *> *)rects labels:(NSArray<NSString *> *)labels;
@end

@implementation SafeESPView
- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.backgroundColor = UIColor.clearColor;
        self.userInteractionEnabled = NO;
        self.boxLayers = [NSMutableArray array];
        self.labelLayers = [NSMutableArray array];
        self.targetRects = @[];
        self.targetLabels = @[];
        self.accessibilityLabel = @"Synthetic ESP demonstration overlay";
    }
    return self;
}

- (void)updateWithRects:(NSArray<NSValue *> *)rects labels:(NSArray<NSString *> *)labels {
    self.targetRects = rects;
    self.targetLabels = labels;
    [self setNeedsLayout];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    while (self.boxLayers.count < self.targetRects.count) {
        CAShapeLayer *box = [CAShapeLayer layer];
        box.fillColor = UIColor.clearColor.CGColor;
        box.strokeColor = [UIColor colorWithRed:0.15 green:0.95 blue:0.55 alpha:0.95].CGColor;
        box.lineWidth = 2.0;
        [self.layer addSublayer:box];
        [self.boxLayers addObject:box];

        CATextLayer *label = [CATextLayer layer];
        label.foregroundColor = UIColor.whiteColor.CGColor;
        label.backgroundColor = [UIColor colorWithWhite:0 alpha:0.72].CGColor;
        label.fontSize = 12.0;
        label.contentsScale = UIScreen.mainScreen.scale;
        label.alignmentMode = kCAAlignmentCenter;
        label.cornerRadius = 3.0;
        label.masksToBounds = YES;
        [self.layer addSublayer:label];
        [self.labelLayers addObject:label];
    }

    for (NSUInteger i = 0; i < self.boxLayers.count; i++) {
        BOOL active = i < self.targetRects.count;
        self.boxLayers[i].hidden = !active;
        self.labelLayers[i].hidden = !active;
        if (!active) continue;
        CGRect n = self.targetRects[i].CGRectValue;
        CGRect r = CGRectMake(n.origin.x * CGRectGetWidth(self.bounds),
                              n.origin.y * CGRectGetHeight(self.bounds),
                              n.size.width * CGRectGetWidth(self.bounds),
                              n.size.height * CGRectGetHeight(self.bounds));
        self.boxLayers[i].path = [UIBezierPath bezierPathWithRect:r].CGPath;
        self.labelLayers[i].string = self.targetLabels[i];
        self.labelLayers[i].frame = CGRectMake(r.origin.x, MAX(0, r.origin.y - 19),
                                                MAX(72, r.size.width), 17);
    }
}
@end

static SafeESPView *gOverlay = nil;

BOOL SafeESPAttachToWindow(UIWindow *window) {
    NSCAssert(NSThread.isMainThread, @"SafeESP calls must run on the main thread.");
    if (!window || gOverlay) return NO;
    SafeESPView *view = [[SafeESPView alloc] initWithFrame:window.bounds];
    view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [window addSubview:view];
    gOverlay = view;

    SafeESPTarget demo[] = {
        { .normalizedBounds = CGRectMake(0.18, 0.22, 0.16, 0.34), .distanceMeters = 18.4f, .visible = YES },
        { .normalizedBounds = CGRectMake(0.62, 0.31, 0.14, 0.30), .distanceMeters = 42.7f, .visible = YES }
    };
    SafeESPSetTargets(demo, sizeof(demo) / sizeof(demo[0]));
    return YES;
}

void SafeESPSetTargets(const SafeESPTarget *targets, NSUInteger count) {
    NSCAssert(NSThread.isMainThread, @"SafeESP calls must run on the main thread.");
    if (!gOverlay) return;
    NSMutableArray<NSValue *> *rects = [NSMutableArray arrayWithCapacity:count];
    NSMutableArray<NSString *> *labels = [NSMutableArray arrayWithCapacity:count];
    for (NSUInteger i = 0; i < count; i++) {
        CGRect r = targets[i].normalizedBounds;
        r.origin.x = MIN(1.0, MAX(0.0, r.origin.x));
        r.origin.y = MIN(1.0, MAX(0.0, r.origin.y));
        r.size.width = MIN(1.0 - r.origin.x, MAX(0.0, r.size.width));
        r.size.height = MIN(1.0 - r.origin.y, MAX(0.0, r.size.height));
        [rects addObject:[NSValue valueWithCGRect:r]];
        NSString *state = targets[i].visible ? @"VISIBLE" : @"SIMULATED";
        [labels addObject:[NSString stringWithFormat:@"%@  %.1fm", state,
                           MAX(0.0f, targets[i].distanceMeters)]];
    }
    [gOverlay updateWithRects:rects labels:labels];
}

void SafeESPDetach(void) {
    NSCAssert(NSThread.isMainThread, @"SafeESP calls must run on the main thread.");
    [gOverlay removeFromSuperview];
    gOverlay = nil;
}
