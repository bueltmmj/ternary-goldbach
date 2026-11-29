#!/usr/bin/env bash
export PATH=$HOME/.elan/bin:$PATH
cd ~/src/goldbach
echo "START $(date -u +%FT%TZ)"
lake build Bridge BridgeChallenge BridgeSolution; echo "BUILD exit=$? $(date -u +%FT%TZ)"
echo "DONE $(date -u +%FT%TZ)"
