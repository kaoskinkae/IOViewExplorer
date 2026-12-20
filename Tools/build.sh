#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
app=IOViewExplorer.app/Contents
mkdir -p "$app/MacOS" "$app/Resources"
cp Info.plist "$app/"
swiftc Sources/*.swift Languages/*.swift -o "$app/MacOS/IOViewExplorer.new"
mv "$app/MacOS/IOViewExplorer.new" "$app/MacOS/IOViewExplorer"
cp Icons/Moray.png "$app/Resources/Moray.png"
cp Icons/Moray.icns "$app/Resources/"
codesign --force --sign - IOViewExplorer.app
codesign --verify IOViewExplorer.app
