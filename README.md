# MOON iOS Widget
SwiftUI + WidgetKit starter. Medium home-screen widget, Seoul/KST date and time, flat vector moon phase, blue angular graphic style, green Shadow Time from 00:00–00:59, plain yellow FULL MOON label.

## Build on macOS
Install Xcode and XcodeGen, then:
```sh
brew install xcodegen
xcodegen generate
xcodebuild -project MOON.xcodeproj -scheme MOON -sdk iphoneos -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```
GitHub Actions runs this unsigned build and uploads the `.app` artifact.

**Important:** The artifact is unsigned, not a ready-to-install IPA. Physical-device installation requires signing and provisioning. Free Apple ID provisioning is typically valid for 7 days. Widget extension signing/capabilities must be tested; do not assume AltStore automatically resolves every extension-signing issue. iOS controls widget refresh timing, so exact minute-perfect transitions are not guaranteed.
