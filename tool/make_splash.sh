#!/bin/sh
# Builds the native launch-screen images from assets/images/logo.png.
set -e
cd "$(dirname "$0")/.."
R=android/app/src/main/res
I=ios/Runner/Assets.xcassets/LaunchImage.imageset
mkdir -p "$R/drawable-xxhdpi"

# Android before 12: the full logo, 140x186dp at xxhdpi.
sips -z 558 420 assets/images/logo.png --out "$R/drawable-xxhdpi/launch_logo.png" >/dev/null

# Android 12+: the icon canvas is 288dp with a 192dp visible circle, so the
# logo (about 150dp tall) sits centred on an 864px transparent square.
T=$(mktemp -d)
sips -z 450 338 assets/images/logo.png --out "$T/logo.png" >/dev/null
sips --padToHeightWidth 864 864 "$T/logo.png" --out "$R/drawable-nodpi/splash_icon.png" >/dev/null
rm -rf "$T"

# iOS launch image, 140x186pt.
sips -z 186 140 assets/images/logo.png --out "$I/LaunchImage.png" >/dev/null
sips -z 372 280 assets/images/logo.png --out "$I/LaunchImage@2x.png" >/dev/null
sips -z 558 420 assets/images/logo.png --out "$I/LaunchImage@3x.png" >/dev/null

sips -g pixelWidth -g pixelHeight -g hasAlpha \
  "$R/drawable-nodpi/splash_icon.png" "$R/drawable-xxhdpi/launch_logo.png" "$I/LaunchImage@3x.png"
echo SPLASH_DONE
