#!/usr/bin/env bash
# Layered test runner for Komorebi.
#
#   Layer 1 — UNIT: pure-logic tests (tests/test_*.gd) run via --script. Fast, no
#             autoloads, no rendering. Each quits with its own failure count.
#   Layer 2 — INTEGRATION + E2E: boots the real project headless with `--test`, so all
#             autoload singletons are live, then tests/e2e.gd spawns a player + spirit,
#             simulates physics frames, and asserts the systems work together.
#
# Exit code = total failures across all layers. Usage: tools/test.sh
set -uo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
fail=0

echo "── Layer 1: UNIT ─────────────────────────────"
for t in "$HERE"/tests/test_*.gd; do
  rel="res://tests/$(basename "$t")"
  godot --headless --path "$HERE" --script "$rel"
  code=$?
  [ "$code" -ne 0 ] && fail=$((fail + code))
done

echo "── Layer 2: INTEGRATION + E2E (in-engine) ────"
# Run the booted project; kill-guard in case a regression hangs the loop (macOS has no
# `timeout`). e2e.gd normally quits itself within ~1s.
godot --headless --path "$HERE" -- --test &
pid=$!
( sleep 30; kill "$pid" 2>/dev/null ) &
guard=$!
wait "$pid"
code=$?
kill "$guard" 2>/dev/null
[ "$code" -ne 0 ] && fail=$((fail + code))

echo "──────────────────────────────────────────────"
[ "$fail" -eq 0 ] && echo "ALL TESTS PASS" || echo "TESTS FAILED ($fail)"
exit "$fail"
