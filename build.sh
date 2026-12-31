#!/bin/bash
# Tests everything and leaves the two programs in bin/.
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.blood/bin:$PATH"
blood check && blood test
blood build jcmouse.main -o bin/jcmouse
(cd practice && blood check && blood test && blood build practice.main -o ../bin/practice)

# The application: one thing to copy to another Mac, with its own name in the permissions list.
app="bin/Joy-Con Mouse.app"
rm -rf "$app"; mkdir -p "$app/Contents/MacOS"
cp bin/jcmouse bin/practice "$app/Contents/MacOS/"
cat > "$app/Contents/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.joycon-mouse</string>
<key>CFBundleName</key><string>Joy-Con Mouse</string>
<key>CFBundleExecutable</key><string>jcmouse</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
codesign --force --sign - --identifier local.joycon-mouse.practice "$app/Contents/MacOS/practice"
codesign --force --sign - "$app"
(cd bin && rm -f Joy-Con-Mouse.zip && ditto -c -k --keepParent "Joy-Con Mouse.app" Joy-Con-Mouse.zip)
echo "Ready: bin/jcmouse, bin/practice, $app and bin/Joy-Con-Mouse.zip"
