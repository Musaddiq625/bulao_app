# Resolve "No space left on device" Build Error

The build is failing because your Mac has only **862 MB** of available disk space. Xcode requires significantly more space to generate build artifacts (DerivedData), especially for projects with heavy dependencies like Firebase.

## User Review Required

> [!IMPORTANT]
> This plan involves deleting build caches and temporary files. This is safe and will not delete your source code, but the first build after cleaning will take longer as everything needs to be re-downloaded and re-compiled.

## Proposed Steps

### 1. Clear Flutter and CocoaPods Caches
We will clear the Flutter build artifacts and the iOS-specific dependency caches.

- Run `flutter clean`
- Run `rm -rf ios/Pods ios/Podfile.lock`

### 2. Clear Xcode DerivedData
Xcode stores gigabytes of temporary build data in a global directory. This is the most common cause of "disk full" errors for developers.

- Run `rm -rf ~/Library/Developer/Xcode/DerivedData/*`

### 3. Clear Xcode Simulator Caches (Optional but recommended)
Simulators can accumulate a lot of data over time.

- Run `xcrun simctl delete unavailable` (removes old/unavailable simulators)

## Verification Plan

### Automated Tests
- Run `df -h /` to verify available space has increased.
- Run `flutter pub get` and then attempt the build again.

### Manual Verification
- Attempt to build the app again on the iPhone 17 Pro Max simulator.
