#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
mkdir -p build/panels
sed '/^let explorer = Explorer()/,$d' Sources/main.swift > build/panels/main.swift
cat Tests/Panels/storage.swift >> build/panels/main.swift
files=()
for f in Sources/*.swift; do if [[ "$f" != Sources/main.swift ]]; then files+=("$f"); fi; done
swiftc -whole-module-optimization -Onone -module-cache-path /private/tmp/IOViewModuleCache -F "$PWD/Vendor" -framework Sparkle -Xlinker -rpath -Xlinker "$PWD/Vendor" -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker Info.plist "${files[@]}" build/panels/main.swift -o build/panels/check
build/panels/check
