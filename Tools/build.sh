#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
sh Tools/dependency.sh
app=IOViewExplorer.app/Contents
mkdir -p "$app/MacOS" "$app/Frameworks" build
cp Info.plist "$app/"
ditto Icons "$app/Resources"
ditto Vendor/Sparkle.framework "$app/Frameworks/Sparkle.framework"
for arch in x86_64 arm64; do
swiftc -target "$arch-apple-macosx26.0" -module-cache-path "$PWD/build/ModuleCache" -F "$PWD/Vendor" -framework Sparkle -Xlinker -rpath -Xlinker @executable_path/../Frameworks Sources/*.swift -o build/$arch
done
lipo -create build/x86_64 build/arm64 -output "$app/MacOS/IOViewExplorer"
codesign --force --sign - IOViewExplorer.app
codesign --verify --deep --strict IOViewExplorer.app
lipo -archs "$app/MacOS/IOViewExplorer"
ditto -c -k --keepParent IOViewExplorer.app IOViewExplorer-1.8.15-Universal.zip
