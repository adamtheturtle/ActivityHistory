#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
swiftc -swift-version 6 Sources/ActivityHistory/*.swift Integration/main.swift -o "$work/history"
pids=()
for ((start=0; start<200; start+=20)); do
    "$work/history" "$work/events.jsonl" "$start" &
    pids+=("$!")
done
for pid in "${pids[@]}"; do
    wait "$pid"
done
"$work/history" "$work/events.jsonl" verify
