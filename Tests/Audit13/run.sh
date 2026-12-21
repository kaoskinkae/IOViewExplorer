#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
mkdir -p build
swiftc -module-cache-path /private/tmp/IOViewModuleCache Sources/{Registry,History,Snapshot,Archive,Export}.swift Tests/Audit13/main.swift -o build/check13
build/check13
python3 Tests/Audit13/verify.py
swiftc -module-cache-path /private/tmp/IOViewModuleCache Sources/{Registry,History,Snapshot,Archive}.swift Tests/main.swift -o build/registry
build/registry
