#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
mkdir -p build/restore
sed '/^let explorer = Explorer()/,$d' Sources/main.swift > build/restore/main.swift
cat Tests/Restore/check.swift >> build/restore/main.swift
files=()
for f in Sources/*.swift; do if [[ "$f" != Sources/main.swift ]]; then files+=("$f"); fi; done
swiftc -whole-module-optimization -Onone -module-cache-path /private/tmp/IOViewModuleCache -F "$PWD/Vendor" -framework Sparkle -Xlinker -rpath -Xlinker "$PWD/Vendor" -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker Info.plist "${files[@]}" build/restore/main.swift -o build/restore/check
build/restore/check
