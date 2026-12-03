#!/bin/bash
# Build nhanh trên Mac (cần Xcode + xcodegen)
set -e
cd "$(dirname "$0")"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "Chưa có xcodegen. Cài bằng: brew install xcodegen"
  exit 1
fi

xcodegen generate

xcodebuild \
  -project ZakaOptimize.xcodeproj \
  -target ZakaOptimize \
  -configuration Release \
  -sdk iphoneos \
  SYMROOT=build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

APP="build/Release-iphoneos/ZakaOptimize.app"
rm -rf Payload ZakaOptimize-unsigned.ipa
mkdir -p Payload
cp -R "$APP" Payload/
zip -qry ZakaOptimize-unsigned.ipa Payload

echo ""
echo "Xong: $(pwd)/ZakaOptimize-unsigned.ipa"
echo "Đưa file này vào eSign để ký."
