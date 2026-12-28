#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
mkdir -p build/graphics
sed '/^let explorer = Explorer()/,$d' Sources/main.swift > build/graphics/main.swift
cat Tests/Graphics/check.swift >> build/graphics/main.swift
files=()
for f in Sources/*.swift; do if [[ "$f" != Sources/main.swift ]]; then files+=("$f"); fi; done
swiftc -j 4 -module-cache-path "$PWD/build/ModuleCache" -F Vendor -framework Sparkle -Xlinker -rpath -Xlinker "$PWD/Vendor" "${files[@]}" build/graphics/main.swift -o build/graphics/check
build/graphics/check
