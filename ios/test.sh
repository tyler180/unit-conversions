#!/bin/sh
set -eu
cd "$(dirname "$0")"
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
swiftc -module-cache-path "$build/cache" Benchmarks/Conversion.swift Tests/main.swift -o "$build/tests"
"$build/tests"
