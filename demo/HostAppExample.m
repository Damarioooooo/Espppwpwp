#import <UIKit/UIKit.h>
#import "SafeESP.h"

// Call after your own app has created and displayed its UIWindow.
static void StartSyntheticOverlay(UIWindow *window) {
    SafeESPAttachToWindow(window);
    SafeESPTarget targets[] = {
        { .normalizedBounds = CGRectMake(0.25, 0.20, 0.12, 0.32), .distanceMeters = 12.0f, .visible = YES },
        { .normalizedBounds = CGRectMake(0.58, 0.38, 0.17, 0.28), .distanceMeters = 31.5f, .visible = NO }
    };
    SafeESPSetTargets(targets, 2);
}
