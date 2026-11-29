#!/usr/bin/env bash
# Build the three theorems of Bridge.lean and print their axioms. See bridge/REPORT.md.
# Needs: Linux, git, curl, elan (Lean v4.35.0 is installed on first use), about 64 core-hours,
# at least 32 GB of memory and 60 GB of disk. Run from anywhere in the repository.
# This collects the commands that were run by hand; it has not itself been run end to end.
set -uo pipefail
export PATH="$HOME/.elan/bin:$PATH"
cd "$(dirname "$0")/../.."

echo "=== $(date -u +%FT%TZ) commit $(git rev-parse HEAD)"
lean --version || { echo "lean is not on PATH: install elan (see COMPARATOR.md)"; exit 2; }

echo "=== $(date -u +%FT%TZ) Mathlib's prebuilt files"
lake exe cache get || exit 2

echo "=== $(date -u +%FT%TZ) build"
# A module can be killed for lack of memory when several heavy ones compile at once; Lake keeps
# what it has built, so a retry compiles only what is left.
ok=0
for attempt in 1 2 3; do
  if lake build Bridge BridgeChallenge BridgeSolution; then ok=1; break; fi
  echo "build attempt $attempt failed; retrying"
done
[ "$ok" = 1 ] || { echo "the build failed three times"; exit 1; }

echo "=== $(date -u +%FT%TZ) done"
echo "The three 'depends on axioms' lines above should each list only"
echo "[propext, Classical.choice, Quot.sound]. Next: comparator/bridge-run.sh"
