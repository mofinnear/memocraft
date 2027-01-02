#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/Sources/main.swift"
VERSION="${MEMOCRAFT_VERSION:-1.3.1}"
MODE="install"
DIST_DIR="$ROOT/dist"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dist)
      MODE="dist"
      shift
      ;;
    --release)
      MODE="release"
      if [[ $# -gt 1 && "${2:-}" != --* ]]; then
        VERSION="$2"
        shift 2
      else
        shift
      fi
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

BUILD_TMP="${BUILD_TMP:-$ROOT/.build/memocraft}"
mkdir -p "$BUILD_TMP"

if [[ "$MODE" == "install" ]]; then
  APP_BUNDLE="${APP_BUNDLE:-/Applications/MemoCraft.app}"
else
  mkdir -p "$DIST_DIR"
  APP_BUNDLE="$BUILD_TMP/MemoCraft.app"
  rm -rf "$APP_BUNDLE"
fi

echo "[1/4] Compiling MemoCraft v${VERSION} universal binary (arm64 + x86_64, minos 13.0)..."
swiftc -O -target arm64-apple-macos13.0 -parse-as-library \
  -framework SwiftUI -framework AppKit -framework CryptoKit -framework ImageIO -framework UniformTypeIdentifiers \
  "$SRC" -o "$BUILD_TMP/MemoCraft-arm64"

swiftc -O -target x86_64-apple-macos13.0 -parse-as-library \
  -framework SwiftUI -framework AppKit -framework CryptoKit -framework ImageIO -framework UniformTypeIdentifiers \
  "$SRC" -o "$BUILD_TMP/MemoCraft-x86_64"

lipo -create -output "$BUILD_TMP/MemoCraft" "$BUILD_TMP/MemoCraft-arm64" "$BUILD_TMP/MemoCraft-x86_64"

echo "[2/4] Assembling $APP_BUNDLE ..."
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"
cp "$BUILD_TMP/MemoCraft" "$APP_BUNDLE/Contents/MacOS/MemoCraft"
chmod +x "$APP_BUNDLE/Contents/MacOS/MemoCraft"

if [[ -f "$ROOT/assets/MemoCraft.icns" ]]; then
  cp "$ROOT/assets/MemoCraft.icns" "$APP_BUNDLE/Contents/Resources/MemoCraft.icns"
elif [[ -f "$ROOT/assets/memocraft-512.png" ]]; then
  ICONSET="$BUILD_TMP/MemoCraft.iconset"
  rm -rf "$ICONSET"
  mkdir -p "$ICONSET"
  for sz in 16 32 128 256 512; do
    sips -z "$sz" "$sz" "$ROOT/assets/memocraft-512.png" --out "$ICONSET/icon_${sz}x${sz}.png" >/dev/null
    sz2=$((sz * 2))
    if [[ "$sz2" -le 512 ]]; then
      sips -z "$sz2" "$sz2" "$ROOT/assets/memocraft-512.png" --out "$ICONSET/icon_${sz}x${sz}@2x.png" >/dev/null
    fi
  done
  cp "$ROOT/assets/memocraft-512.png" "$ICONSET/icon_512x512@2x.png"
  iconutil -c icns "$ICONSET" -o "$APP_BUNDLE/Contents/Resources/MemoCraft.icns"
fi

cat > "$APP_BUNDLE/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleLocalizations</key>
  <array>
    <string>en</string>
    <string>zh-Hans</string>
    <string>zh-Hant</string>
    <string>ja</string>
    <string>ko</string>
  </array>
  <key>CFBundleDisplayName</key>
  <string>MemoCraft</string>
  <key>CFBundleName</key>
  <string>MemoCraft</string>
  <key>CFBundleExecutable</key>
  <string>MemoCraft</string>
  <key>CFBundleIdentifier</key>
  <string>io.github.mofinnear.memocraft</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>${VERSION}</string>
  <key>CFBundleVersion</key>
  <string>${VERSION}</string>
  <key>CFBundleIconFile</key>
  <string>MemoCraft</string>
  <key>LSApplicationCategoryType</key>
  <string>public.app-category.productivity</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSHumanReadableCopyright</key>
  <string>MIT License — mofinnear &amp; MemoCraft Contributors</string>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
  <key>CFBundleDocumentTypes</key>
  <array>
    <dict>
      <key>CFBundleTypeName</key>
      <string>Markdown Document</string>
      <key>CFBundleTypeRole</key>
      <string>Editor</string>
      <key>LSHandlerRank</key>
      <string>Alternate</string>
      <key>CFBundleTypeExtensions</key>
      <array>
        <string>md</string>
        <string>markdown</string>
        <string>txt</string>
      </array>
      <key>LSItemContentTypes</key>
      <array>
        <string>net.daringfireball.markdown</string>
        <string>public.plain-text</string>
      </array>
    </dict>
  </array>
</dict>
</plist>
PLIST

plutil -lint "$APP_BUNDLE/Contents/Info.plist"

echo "[3/4] Ad-hoc signing & verifying..."
xattr -cr "$APP_BUNDLE" 2>/dev/null || true
codesign --force --deep --sign - "$APP_BUNDLE"
codesign -v "$APP_BUNDLE"

echo "[4/4] Running headless self-test..."
"$APP_BUNDLE/Contents/MacOS/MemoCraft" --version
"$APP_BUNDLE/Contents/MacOS/MemoCraft" --self-test
file "$APP_BUNDLE/Contents/MacOS/MemoCraft"

if [[ "$MODE" == "install" ]]; then
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -R -trusted "$APP_BUNDLE" >/dev/null 2>&1 || true
  echo "[DONE] Installed $APP_BUNDLE"
else
  DMG_NAME="memocraft-${VERSION}-macos-universal.dmg"
  DMG_PATH="$DIST_DIR/$DMG_NAME"
  STAGING="$BUILD_TMP/dmg-staging"
  rm -rf "$STAGING" "$DMG_PATH"
  mkdir -p "$STAGING"
  cp -R "$APP_BUNDLE" "$STAGING/MemoCraft.app"
  ln -s /Applications "$STAGING/Applications"
  hdiutil create -volname "MemoCraft ${VERSION}" -srcfolder "$STAGING" -ov -format UDZO "$DMG_PATH"
  (cd "$DIST_DIR" && shasum -a 256 "$DMG_NAME" > SHA256SUMS.txt)
  echo "[DONE] Packaged $DMG_PATH"
  cat "$DIST_DIR/SHA256SUMS.txt"
fi
