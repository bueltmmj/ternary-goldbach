#!/usr/bin/env bash
# Runs Comparator on the three theorems of Bridge.lean and keeps a log. See BRIDGE.md.
export PATH=$HOME/.elan/bin:$PATH
cd "$(dirname "$0")/.."
mkdir -p comparator/logs
LOG="comparator/logs/bridge-$(date -u +%Y%m%dT%H%M%SZ).log"
exec > >(tee -a "$LOG") 2>&1
echo "=== $(date -u +%FT%TZ) setup"
echo "commit: $(git rev-parse HEAD) "
echo "machine: $(nproc) cores, $(free -g | awk '/^Mem:/ {print $2}') GB, $(uname -sr), $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2)"
lean --version; bwrap --version
echo "=== $(date -u +%FT%TZ) lake comparator"
time lake comparator --config comparator/bridge-config.json
status=$?
echo "=== $(date -u +%FT%TZ) done"
echo "VERDICT exit code $status"
