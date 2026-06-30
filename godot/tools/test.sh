#!/usr/bin/env bash
# Run all headless GDScript logic tests (tests/test_*.gd). Exit non-zero on any
# failure (each test quits with its failure count). Usage: tools/test.sh
set -uo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
for t in "$HERE"/tests/test_*.gd; do
  rel="res://tests/$(basename "$t")"
  godot --headless --path "$HERE" --script "$rel"
  code=$?
  [ "$code" -ne 0 ] && fail=$((fail + code))
done
[ "$fail" -eq 0 ] && echo "ALL TESTS PASS" || echo "TESTS FAILED ($fail)"
exit "$fail"
