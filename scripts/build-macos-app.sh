#!/usr/bin/env bash
set -euo pipefail

# Build QuietBlood.app for macOS (Apple Silicon) and optionally install to /Applications.
# Usage:
#   ./scripts/build-macos-app.sh
#   ./scripts/build-macos-app.sh --install

export PATH="$HOME/.blood/bin:$PATH"

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
APP_BUNDLE="$DIST_DIR/QuietBlood.app"
MACOS_DIR="$APP_BUNDLE/Contents/MacOS"
RES_DIR="$APP_BUNDLE/Contents/Resources"

if ! command -v blood >/dev/null 2>&1; then
  echo "error: 'blood' not found in PATH. Install it via: curl -fsSL https://blood-lang.org/install.sh | sh" >&2
  exit 1
fi

cd "$ROOT_DIR"

echo "==> Fetching packages & running tests..."
blood pkg fetch
blood test

echo "==> Building release binaries (QuietBlood + bnote)..."
mkdir -p "$MACOS_DIR" "$RES_DIR"
blood build qb_app.main -o "$MACOS_DIR/QuietBlood"
blood build qb_cli.main -o "$MACOS_DIR/bnote"
chmod +x "$MACOS_DIR/QuietBlood" "$MACOS_DIR/bnote"

echo "==> Generating Info.plist..."
cat > "$APP_BUNDLE/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>QuietBlood</string>
    <key>CFBundleExecutable</key>
    <string>QuietBlood</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>dev.quietblood.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>QuietBlood</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.2.0</string>
    <key>CFBundleVersion</key>
    <string>2</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>CFBundleDocumentTypes</key>
    <array>
        <dict>
            <key>CFBundleTypeName</key>
            <string>Markdown Document</string>
            <key>CFBundleTypeRole</key>
            <string>Editor</string>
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

# Generate a clean native macOS AppIcon.icns when running on macOS
if [[ "$(uname -s)" == "Darwin" ]] && command -v iconutil >/dev/null 2>&1 && command -v sips >/dev/null 2>&1; then
  echo "==> Generating native macOS AppIcon.icns..."
  ICON_TMP="$(mktemp -d)"
  ICONSET="$ICON_TMP/AppIcon.iconset"
  mkdir -p "$ICONSET"

  python3 - "$ICON_TMP/base.png" <<'PY'
import struct, zlib, sys

W = H = 512
rows = bytearray()
for y in range(H):
    rows.append(0)
    for x in range(W):
        # Soft rounded-square warm dark slate card with subtle blue accent bar
        dx = abs(x - 255.5)
        dy = abs(y - 255.5)
        r = 104.0
        in_card = (dx <= 220 - r and dy <= 220) or (dy <= 220 - r and dx <= 220) or ((dx - (220 - r))**2 + (dy - (220 - r))**2 <= r*r)
        if not in_card:
            rows.extend((0, 0, 0, 0))
            continue
        # Paper sheet on right, quiet sidebar on left
        if x < 176:
            R, G, B = 242, 240, 234
        else:
            R, G, B = 255, 255, 255
        # Subtle divider
        if x == 176:
            R, G, B = 224, 222, 216
        # Accent active pill on sidebar
        if 64 <= x <= 156 and 160 <= y <= 192:
            R, G, B = 37, 99, 235
        # Clean typography lines on note page
        if 212 <= x <= 380 and 156 <= y <= 182:
            R, G, B = 29, 29, 31
        elif 212 <= x <= 420 and (214 <= y <= 230 or 252 <= y <= 268 or 290 <= y <= 306):
            R, G, B = 110, 110, 115
        elif 212 <= x <= 340 and 328 <= y <= 344:
            R, G, B = 110, 110, 115
        rows.extend((R, G, B, 255))

def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff)

ihdr = struct.pack(">IIBBBBB", W, H, 8, 6, 0, 0, 0)
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(bytes(rows), 9)) + chunk(b"IEND", b"")
with open(sys.argv[1], "wb") as f:
    f.write(png)
PY

  for sz in 16 32 128 256 512; do
    sips -z "$sz" "$sz" "$ICON_TMP/base.png" --out "$ICONSET/icon_${sz}x${sz}.png" >/dev/null
    sz2=$((sz * 2))
    if [ "$sz2" -le 512 ]; then
      sips -z "$sz2" "$sz2" "$ICON_TMP/base.png" --out "$ICONSET/icon_${sz}x${sz}@2x.png" >/dev/null
    fi
  done
  iconutil -c icns "$ICONSET" -o "$RES_DIR/AppIcon.icns"
  rm -rf "$ICON_TMP"
fi

if [[ "$(uname -s)" == "Darwin" ]]; then
  echo "==> Signing QuietBlood.app (ad-hoc for Apple Silicon)..."
  xattr -cr "$APP_BUNDLE" 2>/dev/null || true
  codesign --force --deep --sign - "$APP_BUNDLE"
fi

echo "==> Built: $APP_BUNDLE"

if [[ "${1:-}" == "--install" ]]; then
  echo "==> Installing to /Applications/QuietBlood.app..."
  rm -rf /Applications/QuietBlood.app
  cp -R "$APP_BUNDLE" /Applications/QuietBlood.app
  if [[ "$(uname -s)" == "Darwin" ]]; then
    xattr -cr /Applications/QuietBlood.app 2>/dev/null || true
    codesign --force --deep --sign - /Applications/QuietBlood.app
  fi
  echo "Done! Launch QuietBlood from Spotlight or /Applications/QuietBlood.app."
  echo "Optional CLI symlink: ln -sf /Applications/QuietBlood.app/Contents/MacOS/bnote /usr/local/bin/bnote"
else
  echo "Run with --install to copy to /Applications/QuietBlood.app"
fi
