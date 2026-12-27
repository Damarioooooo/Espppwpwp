#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// Synthetic demo target. Coordinates are normalized to overlay bounds (0...1).
typedef struct {
    CGRect normalizedBounds;
    float distanceMeters;
    BOOL visible;
} SafeESPTarget;

/// Attach a non-interactive overlay to a UIWindow owned by your app. Main thread only.
FOUNDATION_EXPORT BOOL SafeESPAttachToWindow(UIWindow *window);

/// Replace synthetic demo targets. Pass NULL and count 0 to clear.
FOUNDATION_EXPORT void SafeESPSetTargets(const SafeESPTarget * _Nullable targets, NSUInteger count);

/// Remove the overlay from its host window. Main thread only.
FOUNDATION_EXPORT void SafeESPDetach(void);

NS_ASSUME_NONNULL_END
