# SafeESP — iOS synthetic overlay dylib

An ARM64/ARM64e Objective-C++ dynamic library that draws bounding boxes and distance labels for **synthetic test targets** inside an app you own or are authorized to modify.

It does not inspect another process, read Call of Duty: Mobile memory, discover real opponents, interact with game internals, or bypass anti-cheat.

## Build

Requires macOS, Xcode command-line tools, and Theos:

```sh
export THEOS="$HOME/theos"
make clean
make
```

Theos builds for iOS 14.0+ and ARM64/ARM64e. This repository contains source; a compiled dylib is not included because the Apple SDK and Theos toolchain are not available in this environment.

## Integrate into your own app

1. Build `SafeESP.dylib` with Theos.
2. Add `include/SafeESP.h` to your app target.
3. Link and sign the dylib as part of your own app.
4. After creating your app's `UIWindow`, call `SafeESPAttachToWindow(window)` on the main thread.
5. Supply normalized test rectangles through `SafeESPSetTargets(...)`.
6. Call `SafeESPDetach()` when finished.

See `demo/HostAppExample.m`.

## Target data

`normalizedBounds` is a rectangle in the range 0.0–1.0 relative to overlay bounds. `distanceMeters` is display-only synthetic data. `visible` controls the label and does not reveal or obtain game state.

## Notes

- ARC enabled; UIKit and QuartzCore linked.
- All exported API calls must run on the main thread.
- Overlay is non-interactive and does not intercept touches.
- Use only in an app you own or are authorized to modify.
