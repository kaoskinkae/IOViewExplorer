#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
mkdir -p build/refresh
cat Tests/Refresh/check.swift Sources/main.swift > build/refresh/main.swift
files=()
for f in Sources/*.swift; do if [[ "$f" != Sources/main.swift ]]; then files+=("$f"); fi; done
swiftc -module-cache-path /private/tmp/IOViewModuleCache -F "$PWD/Vendor" -framework Sparkle -Xlinker -rpath -Xlinker "$PWD/Vendor" "${files[@]}" build/refresh/main.swift -o build/refresh/test
build/refresh/test
