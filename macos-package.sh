#!/usr/bin/env bash

# Safety flags for any error
set -euo pipefail

# Bundles game before packaging
source ./bundle.sh

echo "Setting up variables"
GAME_NAME="platboomer"
BUNDLE_DEPENDENCIES_DIR="bundle-dependencies"
ZIPPED_LOVE="love-11.5-macos.zip"
ZIPPED_LOVE_DIR="$BUNDLE_DEPENDENCIES_DIR/$ZIPPED_LOVE"
LOVE_BUILD="love.app"
LOVE_BUILD_DIR="$BUNDLE_DEPENDENCIES_DIR/$LOVE_BUILD"

echo "Unzipping Love build"
unzip "$ZIPPED_LOVE_DIR" -d "$BUNDLE_DEPENDENCIES_DIR"

echo "Renaming the build"
RENAMED_BUILD="$GAME_NAME.app"
RENAMED_BUILD_DIR="$BUNDLE_DEPENDENCIES_DIR/$RENAMED_BUILD"
mv "$LOVE_BUILD_DIR" "$RENAMED_BUILD_DIR"

echo "Copying game to Love build path"
cp "$OUTPUT_ABS" "$RENAMED_BUILD_DIR/Contents/Resources"

echo "Changing info.plist"
PLIST=""$RENAMED_BUILD_DIR/Contents/Info.plist""
sed -i \
  -e '/<key>CFBundleIdentifier<\/key>/{n;s/<string>.*<\/string>/<string>com.brzueira.platboomer<\/string>/;}' \
  -e '/<key>CFBundleName<\/key>/{n;s/<string>.*<\/string>/<string>Platboomer<\/string>/;}' \
  "$PLIST"

sed -i '/<key>UTExportedTypeDeclarations<\/key>/,/<\/array>/d' "$PLIST"

echo "Managing licenses"
mv "$RENAMED_BUILD_DIR/Contents/Resources/license.txt" "$RENAMED_BUILD_DIR/Contents/Resources/LOVE_LICENSE"
cp "./LICENSE" "$RENAMED_BUILD_DIR/Contents/Resources" && mv "$RENAMED_BUILD_DIR/Contents/Resources/LICENSE" "$RENAMED_BUILD_DIR/Contents/Resources/GAME_LICENSE"

echo "Zipping the package"
PACKAGE_NAME="$GAME_NAME-mac.zip"
zip -ry "./out/$PACKAGE_NAME" "$RENAMED_BUILD_DIR"

echo "Deleting temporary files"
rm -rf "$RENAMED_BUILD_DIR"

echo "$PACKAGE_NAME exported successfully"