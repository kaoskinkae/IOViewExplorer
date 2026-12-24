#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
mkdir -p build/selectors
sed '/^let explorer = Explorer()/,$d' Sources/main.swift > build/selectors/main.swift
cat Tests/Selectors/check.swift >> build/selectors/main.swift
files=()
for f in Sources/*.swift; do if [[ "$f" != Sources/main.swift ]]; then files+=("$f"); fi; done
swiftc -whole-module-optimization -Onone -module-cache-path /private/tmp/IOViewModuleCache -F "$PWD/Vendor" -framework Sparkle -Xlinker -rpath -Xlinker "$PWD/Vendor" -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker Info.plist "${files[@]}" build/selectors/main.swift -o build/selectors/check
build/selectors/check
