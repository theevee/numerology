#!/bin/zsh
# Builds an App Store .ipa without needing a registered device:
# archive unsigned, then let Xcode sign it for distribution on export.
set -e
cd "${0:A:h}/.."
FLUTTER=${FLUTTER:-/Users/theavy/fvm/versions/3.38.0/bin/flutter}
$FLUTTER build ipa --release --no-codesign
xcodebuild -exportArchive \
  -archivePath build/ios/archive/Runner.xcarchive \
  -exportPath build/ios/ipa \
  -exportOptionsPlist ios/ExportOptions.plist \
  -allowProvisioningUpdates
ls -la build/ios/ipa

# Upload to App Store Connect with Xcode's signed-in account: zsh tool/build_ios.sh upload
if [[ "$1" == upload ]]; then
  xcodebuild -exportArchive \
    -archivePath build/ios/archive/Runner.xcarchive \
    -exportPath build/ios/upload \
    -exportOptionsPlist ios/ExportOptionsUpload.plist \
    -allowProvisioningUpdates
fi
