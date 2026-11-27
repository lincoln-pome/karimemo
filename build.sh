#!/bin/bash
# Karimemo.app を生成し、アドホック署名して zip にするスクリプト。
# 使い方: ./build.sh   →  ./Karimemo.app と ./Karimemo.zip が生成される
# 注意: Apple Developer ID での署名・公証はしていない（アドホック署名のみ）。
set -euo pipefail

EXEC_NAME="MemoApp"      # Swift Package のターゲット名（実行ファイル名）
BUNDLE="Karimemo.app"
ZIP="Karimemo.zip"
BUILD_CONFIG="release"

cd "$(dirname "$0")"

echo "==> リリースビルド中（arm64 + x86_64）..."
swift build -c "$BUILD_CONFIG" --arch arm64 --arch x86_64

BIN_PATH="$(swift build -c "$BUILD_CONFIG" --arch arm64 --arch x86_64 --show-bin-path)"

echo "==> .app バンドルを組み立て中..."
rm -rf "$BUNDLE" "$ZIP"
mkdir -p "$BUNDLE/Contents/MacOS"
mkdir -p "$BUNDLE/Contents/Resources"

cp "$BIN_PATH/$EXEC_NAME" "$BUNDLE/Contents/MacOS/$EXEC_NAME"
cp "Resources/Info.plist" "$BUNDLE/Contents/Info.plist"
cp "Resources/karimemo.icns" "$BUNDLE/Contents/Resources/"
cp Resources/menubarTemplate*.png "$BUNDLE/Contents/Resources/"

# KeyboardShortcuts などのリソースバンドルが生成されていれば同梱する
for b in "$BIN_PATH"/*.bundle; do
    [ -e "$b" ] && cp -R "$b" "$BUNDLE/Contents/Resources/" || true
done

echo "==> アドホック署名中..."
codesign --force --deep --sign - "$BUNDLE"
codesign --verify --deep --strict "$BUNDLE"

echo "==> zip 化中..."
ditto -c -k --keepParent "$BUNDLE" "$ZIP"

echo "==> 完了: $(pwd)/$BUNDLE  /  $(pwd)/$ZIP"
echo "    起動: open $BUNDLE"
