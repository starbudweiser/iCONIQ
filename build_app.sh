#!/bin/bash
# Compile iCONIQ.app (release), avec son icône, ses langues et la signature stable, et l'installe dans
# ~/Applications/Applications Personnelles. Usage : ./build_app.sh   (NO_INSTALL=1 : ne pas installer ; VERSION=x.y.z ;
# DEV=1 : édition de développement « iCONIQ dev.app », bundle fr.stephan.iconiq.dev, données à part, laissée dans le dépôt)
set -euo pipefail
cd "$(dirname "$0")"

TOOLS=/Volumes/SKYRIM/TOOLS
DEST="${ICONIQ_INSTALL_DIR:-$HOME/Applications/Applications Personnelles}"
# Sans VERSION, la version de la dernière publication (étiquette git vX.Y.Z) : une copie locale numérotée 1.0.0 serait
# remplacée par la mise à jour automatique, même par une publication plus ancienne que son code (incident du 14/11/2026).
VERSION="${VERSION:-$(git tag --list 'v[0-9]*' --sort=-v:refname 2>/dev/null | head -1 | sed 's/^v//')}"
VERSION="${VERSION:-1.0.0}"
BUILD="$(git rev-list --count HEAD 2>/dev/null || echo 1)"

# Socle et modules communs : copies reprises à chaque build.
[ -f "$TOOLS/DESIGN/Socle/swift/Socle.swift" ] && cp "$TOOLS/DESIGN/Socle/swift/Socle.swift" Sources/iCONIQ/Socle.swift
[ -f "/Volumes/OWC 6To/TAF/DEV/_TOOLS/shared/Updater.swift" ] && cp "/Volumes/OWC 6To/TAF/DEV/_TOOLS/shared/Updater.swift" "/Volumes/OWC 6To/TAF/DEV/_TOOLS/shared/UpdaterView.swift" Sources/iCONIQ/

if [ ! -f assets/iCONIQ.icns ]; then
    TMP="$(mktemp -d)"
    swift scripts/make_icon.swift assets/iCONIQ.png
    mkdir "$TMP/i.iconset"
    for s in 16 32 128 256 512; do
        sips -z $s $s assets/iCONIQ.png --out "$TMP/i.iconset/icon_${s}x${s}.png" >/dev/null
        sips -z $((s*2)) $((s*2)) assets/iCONIQ.png --out "$TMP/i.iconset/icon_${s}x${s}@2x.png" >/dev/null
    done
    iconutil -c icns "$TMP/i.iconset" -o assets/iCONIQ.icns
    rm -rf "$TMP"
fi

swift build -c release
BIN="$(swift build -c release --show-bin-path)/iCONIQ"

if [ -n "${DEV:-}" ]; then APP="iCONIQ dev.app"; BID=fr.stephan.iconiq.dev; NAME=iCONIQ-dev; else APP=iCONIQ.app; BID=fr.stephan.iconiq; NAME=iCONIQ; fi
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/iCONIQ"
# Serveur MCP (pilotage par IA), lancé par les clients MCP ; il vit dans le paquet.
cp "$(dirname "$BIN")/iconiq-mcp" "$APP/Contents/MacOS/iconiq-mcp"
cp assets/iCONIQ.icns "$APP/Contents/Resources/"
cp -R Resources/*.lproj "$APP/Contents/Resources/"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>$NAME</string>
    <key>CFBundleDisplayName</key><string>$NAME</string>
    <key>CFBundleIdentifier</key><string>$BID</string>
    <key>CFBundleExecutable</key><string>iCONIQ</string>
    <key>CFBundleIconFile</key><string>iCONIQ</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>$BUILD</string>
    <key>CFBundleDevelopmentRegion</key><string>en</string>
    <key>CFBundleLocalizations</key><array><string>fr</string><string>en</string><string>es</string><string>it</string></array>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.graphics-design</string>
    <key>NSPrincipalClass</key><string>NSApplication</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>NSHumanReadableCopyright</key><string>© 2026 Starbudweiser</string>
    <key>NSAppTransportSecurity</key><dict><key>NSAllowsArbitraryLoadsInWebContent</key><true/></dict>
    <key>NSRemovableVolumesUsageDescription</key><string>iCONIQ imports your icon libraries from your external drives.</string>
    <key>UTExportedTypeDeclarations</key><array><dict>
      <key>UTTypeIdentifier</key><string>fr.stephan.iconiq.icons</string>
      <key>UTTypeDescription</key><string>iCONIQ icons</string>
      <key>UTTypeConformsTo</key><array><string>public.data</string></array>
    </dict></array>
    <key>CFBundleURLTypes</key><array><dict>
        <key>CFBundleURLName</key><string>fr.stephan.iconiq</string>
        <key>CFBundleURLSchemes</key><array><string>iconiq</string></array>
    </dict></array>
    <key>CFBundleDocumentTypes</key><array><dict>
        <key>CFBundleTypeName</key><string>IconJar</string>
        <key>CFBundleTypeRole</key><string>Viewer</string>
        <key>CFBundleTypeExtensions</key><array><string>iconjar</string><string>ijlibrary</string><string>iconjarlibrary</string></array>
        <key>LSTypeIsPackage</key><true/>
        <key>LSHandlerRank</key><string>Alternate</string>
    </dict></array>
</dict>
</plist>
PLIST
# Édition de dev : pas de mise à jour automatique (elle remplacerait le build par la version publiée).
[ -n "${DEV:-}" ] && /usr/libexec/PlistBuddy -c "Add :LSEnvironment:SKYRIM_TOOLS_NO_UPDATE_CHECK string 1" "$APP/Contents/Info.plist"

if [ -x "/Volumes/OWC 6To/TAF/DEV/_TOOLS/sign_app.sh" ]; then
    "/Volumes/OWC 6To/TAF/DEV/_TOOLS/sign_app.sh" "$APP"
else
    codesign --force --deep --sign - "$APP"   # signature ad hoc hors de ma machine
fi

if [ -z "${DEV:-}" ] && [ "${NO_INSTALL:-0}" != 1 ]; then
    mkdir -p "$DEST"
    osascript -e 'tell application id "fr.stephan.iconiq" to quit' 2>/dev/null || true
    rm -rf "$DEST/$APP"
    cp -R "$APP" "$DEST/"
    echo "Installé : $DEST/$APP"
fi
