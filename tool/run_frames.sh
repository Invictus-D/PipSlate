#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f /tmp/control.apk ]]; then
  adb install -r build/app/outputs/flutter-apk/app-release.apk
  python3 tool/frame_benchmark.py
  exit 0
fi

# Only on the disposable CI emulator. Reset setup state between runs.
[[ "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" == 1 || "$(adb shell getprop ro.boot.qemu | tr -d '\r')" == 1 ]]
mkdir -p paired-results
for tag in control-1 candidate-1 candidate-2 control-2; do
  echo "PAIR $tag"
  adb install -r "/tmp/${tag%-*}.apk"
  # Gradle may generate a new debug key between release builds.
  python3 tool/frame_benchmark.py
  mv perf-smoke-evidence "paired-results/$tag"
  adb uninstall com.app.PipSlate
done
mv paired-results perf-smoke-evidence
