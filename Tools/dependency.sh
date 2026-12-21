#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p Vendor
cd Vendor
if [ ! -f Sparkle.tar.xz ]; then
curl -fL https://github.com/sparkle-project/Sparkle/releases/download/2.11.0/Sparkle-2.11.0.tar.xz -o Sparkle.tmp
mv Sparkle.tmp Sparkle.tar.xz
fi
echo '34940e60a4f8a0b1c3bcbb8a6ecc15a0708b55d0b667e9a3bfc732df354bb89e  Sparkle.tar.xz' | shasum -a 256 -c -
tar -xf Sparkle.tar.xz Sparkle.framework
