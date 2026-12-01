#!/bin/bash
set -euo pipefail

ARCHIVE_PATH="${1:?usage: package-unsigned-ipa.sh path/to/App.xcarchive [output-dir]}"
OUTPUT_DIR="${2:-dist}"
IPA_NAME="Beixiaoguo-iOS-16.1-v1.0.0.ipa"
APP_PATH="$ARCHIVE_PATH/Products/Applications/Beixiaoguo.app"

[[ -d "$APP_PATH" ]] || { echo "Missing device app in archive: $APP_PATH" >&2; exit 1; }
mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/Payload"
ditto "$APP_PATH" "$TMP/Payload/Beixiaoguo.app"

INFO="$TMP/Payload/Beixiaoguo.app/Info.plist"
BUNDLE_ID=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$INFO")
DISPLAY_NAME=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' "$INFO")
MIN_OS=$(/usr/libexec/PlistBuddy -c 'Print :MinimumOSVersion' "$INFO")
EXECUTABLE=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$INFO")

[[ "$BUNDLE_ID" == "com.xiaobei206.beixiaoguo" ]] || { echo "Wrong bundle id: $BUNDLE_ID"; exit 1; }
[[ "$DISPLAY_NAME" == "贝小果" ]] || { echo "Wrong display name: $DISPLAY_NAME"; exit 1; }
[[ "$(printf '%s\n' "$MIN_OS" "16.1" | sort -V | tail -n1)" == "16.1" ]] || {
  echo "MinimumOSVersion $MIN_OS exceeds 16.1"; exit 1;
}
[[ -f "$TMP/Payload/Beixiaoguo.app/$EXECUTABLE" ]] || { echo "Missing executable $EXECUTABLE"; exit 1; }
ARCHS=$(lipo -archs "$TMP/Payload/Beixiaoguo.app/$EXECUTABLE")
[[ " $ARCHS " == *" arm64 "* ]] || { echo "App executable lacks arm64: $ARCHS"; exit 1; }

IPA="$OUTPUT_DIR/$IPA_NAME"
rm -f "$IPA"
(cd "$TMP" && /usr/bin/zip -qry "$IPA" Payload)
unzip -t "$IPA"
unzip -Z1 "$IPA" | grep -q '^Payload/Beixiaoguo.app/Info.plist$'
unzip -Z1 "$IPA" | grep -q "^Payload/Beixiaoguo.app/$EXECUTABLE$"

cat > "$OUTPUT_DIR/IPA-STATUS.txt" <<EOF
Package: $IPA_NAME
Bundle ID: $BUNDLE_ID
Display name: $DISPLAY_NAME
MinimumOSVersion: $MIN_OS
Architectures: $ARCHS
Signature: unsigned by CI; SideStore must re-sign with the user's Apple Account.
Source: Xcode device .xcarchive
EOF

echo "Created and verified: $IPA"
echo "Bundle=$BUNDLE_ID Display=$DISPLAY_NAME MinOS=$MIN_OS Arch=$ARCHS"
