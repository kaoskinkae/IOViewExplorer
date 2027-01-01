#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
mkdir -p build/rp
sed '/^let explorer = Explorer()/,$d' Sources/main.swift > build/rp/main.swift
cat Tests/RootPorts/check.swift >> build/rp/main.swift
files=()
for f in Sources/*.swift; do if [[ "$f" != Sources/main.swift ]]; then files+=("$f"); fi; done
swiftc -j 4 -module-cache-path "$PWD/build/ModuleCache" -F Vendor -framework Sparkle -Xlinker -rpath -Xlinker "$PWD/Vendor" "${files[@]}" build/rp/main.swift -o build/rp/check
build/rp/check
