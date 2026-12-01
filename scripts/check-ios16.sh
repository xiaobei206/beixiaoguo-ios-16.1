#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

grep -q 'iOS: "16.1"' project.yml || { echo "project.yml must target iOS 16.1"; exit 1; }
grep -q 'IPHONEOS_DEPLOYMENT_TARGET: "16.1"' project.yml || { echo "missing explicit deployment target"; exit 1; }
grep -q '.iOS(.v16)' BeixiaoguoCore/Package.swift || { echo "Core package must support iOS 16"; exit 1; }
grep -q 'exact: "1.0.0"' BeixiaoguoCore/Package.swift || { echo "SDK must be pinned to exact 1.0.0"; exit 1; }

if grep -R -n -E '@Observable|@Bindable|@Environment\([^)]*\.self\)|sidebarAdaptable|ContentUnavailableView|^[[:space:]]*Tab\(' Beixiaoguo BeixiaoguoCore/Sources --include='*.swift'; then
  echo "Found a SwiftUI/Observation API outside the iOS 16.1 baseline."
  exit 1
fi

if grep -R -n -E 'IPHONEOS_DEPLOYMENT_TARGET[[:space:]]*=[[:space:]]*1[7-9]\.' . --include='*.yml' --include='*.yaml' --include='*.pbxproj'; then
  echo "A project target appears to require iOS 17 or newer."
  exit 1
fi

echo "Static iOS 16.1 compatibility checks passed."
