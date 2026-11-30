#!/bin/bash
# 在 Mac 上运行，生成自签名开发版 IPA。
# 前提：已用 Xcode 建好工程（假设工程名/方案名为 SDUI），并把源码和资源加入 target。
set -euo pipefail

PROJECT="SDUI.xcodeproj"
SCHEME="SDUI"
ARCHIVE_PATH="build/SDUI.xcarchive"
EXPORT_PATH="build/IPA"

if [ ! -d "$PROJECT" ]; then
  echo "未找到 $PROJECT，请先按「构建IPA.md」用 Xcode 新建工程。"
  exit 1
fi

echo "==> 开始 Archive"
xcodebuild -project "$PROJECT" -scheme "$SCHEME" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE_PATH" \
  CODE_SIGN_STYLE=Automatic \
  -allowProvisioningUpdates \
  archive

echo "==> 开始导出 IPA"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist ExportOptions.plist

echo "==> 完成，IPA 在 $EXPORT_PATH 下"
