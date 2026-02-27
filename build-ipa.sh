#!/bin/bash
# Сборка IPA без подписи (установка на устройство потребует повторной подписи через AltStore/Xcode и т.п.).

set -e
cd "$(dirname "$0")"
SCHEME="Deep Metrics"
ARCHIVE="build/DeepMetrics.xcarchive"
IPA="build/DeepMetrics.ipa"

echo "Очистка…"
rm -rf build
mkdir -p build

echo "Архивирование (без подписи)…"
xcodebuild -scheme "$SCHEME" \
  -destination "generic/platform=iOS" \
  -configuration Release \
  -archivePath "$ARCHIVE" \
  archive \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO

echo "Упаковка IPA…"
cd build
rm -rf Payload "$(basename "$IPA")"
mkdir -p Payload
cp -R "DeepMetrics.xcarchive/Products/Applications/Deep Metrics.app" Payload/
zip -r DeepMetrics.ipa Payload
rm -rf Payload
cd ..

echo "Готово: $IPA"
ls -la "$IPA"
