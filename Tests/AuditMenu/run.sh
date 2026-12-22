#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
mkdir -p build/auditmenu
sed '/^let explorer = Explorer()/,$d' Sources/main.swift > build/auditmenu/main.swift
cat Tests/AuditMenu/check.swift >> build/auditmenu/main.swift
files=()
for f in Sources/*.swift; do if [[ "$f" != Sources/main.swift ]]; then files+=("$f"); fi; done
swiftc -whole-module-optimization -Onone -module-cache-path /private/tmp/IOViewModuleCache -F "$PWD/Vendor" -framework Sparkle -Xlinker -rpath -Xlinker "$PWD/Vendor" -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker Info.plist "${files[@]}" build/auditmenu/main.swift -o build/auditmenu/check
build/auditmenu/check
