# Units for iPhone

A native SwiftUI app for iOS 17 and later. All conversions run offline. The app has no web service dependency and uses no third-party packages. The web app and its release workflow remain separate.

## Run on a simulator

1. Open `Benchmarks.xcodeproj` in full Xcode with an iOS simulator runtime installed.
2. Select the Benchmarks scheme and an iPhone simulator.
3. Press Command-R.

For a physical iPhone, select the Benchmarks target under Signing & Capabilities, choose your development team and replace the placeholder bundle identifier if needed. Select the connected device and run. Signing credentials are not included.

## Use

Choose Length, Weight or Volume and type in any visible row. Long-press a row to copy its value. Each category retains its input while the app is open. The sliders button controls visible units, decimal precision and inch rounding. These preferences persist across launches.

Use decimal points or decimal commas without thousands separators. Fractional inches accept `3 1/2` or `3-1/2`. Feet plus inches accepts `5' 6 1/2"` or `5 ft 6.5 in`. Weight uses avoirdupois ounces. Volume uses US customary liquid units.

## Verification

Run `./test.sh` from this directory with Swift installed. This tests the conversion code independently of SwiftUI.

With full Xcode, build for the simulator from this directory with:

```sh
xcodebuild -project Benchmarks.xcodeproj -scheme Benchmarks -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

On an iPhone, check keyboard entry, switching categories, copy, clearing an input, large text, dark mode and restoring preferences after relaunch. A custom icon and distribution signing are still needed for an App Store release.
