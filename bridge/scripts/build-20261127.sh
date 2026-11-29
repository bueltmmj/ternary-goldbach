#!/usr/bin/env bash
export PATH=$HOME/.elan/bin:$PATH
cd ~/src/goldbach
echo "START $(date -u +%FT%TZ)"
ok=0
for a in 1 2 3; do
  if lake build Bridge BridgeChallenge BridgeSolution; then ok=1; break; fi
  echo "ATTEMPT $a failed $(date -u +%FT%TZ)"
done
echo "BUILD ok=$ok $(date -u +%FT%TZ)"
echo "DONE $(date -u +%FT%TZ)"
