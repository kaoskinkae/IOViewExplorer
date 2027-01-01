#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
mkdir -p build/usb
sed '/^let explorer = Explorer()/,$d' Sources/main.swift > build/usb/main.swift
cat Tests/USB/check.swift >> build/usb/main.swift
files=()
for f in Sources/*.swift; do if [[ "$f" != Sources/main.swift ]]; then files+=("$f"); fi; done
swiftc -j 4 -module-cache-path "$PWD/build/ModuleCache" -F Vendor -framework Sparkle -Xlinker -rpath -Xlinker "$PWD/Vendor" "${files[@]}" build/usb/main.swift -o build/usb/check
build/usb/check
