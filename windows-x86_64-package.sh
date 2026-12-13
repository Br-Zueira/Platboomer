#!/usr/bin/env bash

# Safety flags for any error
set -euo pipefail

# Bundles game before packaging
source ./bundle.sh

echo "Setting up folders"
PACKAGE="platboomer-windows-x86_64"
FOLDER="out/$PACKAGE"
BUNDLE_DEPENDENCIES_DIR="bundle-dependencies"
LOVE="$BUNDLE_DEPENDENCIES_DIR/love-11.5-win64"
rm -rf "$FOLDER" # Cleans up old build, if any
mkdir -p "$FOLDER" # Creates brand new folder

echo "Unzipping Love build"
rm -rf "$LOVE"
unzip "$LOVE.zip" -d "$BUNDLE_DEPENDENCIES_DIR"

echo "Copying dynamic libraries"
cp "$LOVE"/*.dll "$FOLDER" # Copies all dlls into build folder

echo "Copying licenses and readme"
cp "$LOVE/license.txt" "$FOLDER/LICENSE-LOVE.txt" # Copies and renames Love license
cp "LICENSE" "$FOLDER/LICENSE-GAME.txt" # Copies and renames Game license
cp "README.md" "$FOLDER" # Copies readme

echo "Copying icon"
cp "build-assets/logo.ico" "$FOLDER"

echo "Merging binaries"
EXECUTABLE="platboomer.exe"
cat "$LOVE/love.exe" "$OUTPUT" > "$FOLDER/$EXECUTABLE" # Merges love and game bundle into a single executable file

echo "Compressing build"
(cd out && zip -9 -rq "$PACKAGE".zip "$PACKAGE") # Packages game into easily distributable zips

echo "Removing temp"
rm -rf $FOLDER
rm -rf "$LOVE"

echo "'$EXECUTABLE' compiled successfully"
echo "Process successful!"