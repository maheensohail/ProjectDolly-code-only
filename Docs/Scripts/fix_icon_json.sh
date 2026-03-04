#!/bin/bash

ASSETS_DIR="Instagram Sand-box v1/Assets.xcassets"

# Fix all icon imagesets to only reference @2x and @3x (no @1x)
for iconset in "$ASSETS_DIR"/icon_*.imageset; do
    if [ -d "$iconset" ]; then
        # Get the base name from the directory
        basename_dir=$(basename "$iconset" .imageset)
        
        # Find the actual PNG files
        png_2x=$(ls "$iconset"/*-2x.png 2>/dev/null | head -1 | xargs basename)
        png_3x=$(ls "$iconset"/*-3x.png 2>/dev/null | head -1 | xargs basename)
        png_1x=$(ls "$iconset"/*.png 2>/dev/null | grep -v "\-2x\|\-3x" | head -1 | xargs basename)
        
        # Create proper Contents.json
        cat > "$iconset/Contents.json" << ENDCONTENT
{
  "images" : [
    {
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "filename" : "$png_2x",
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "filename" : "$png_3x",
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  },
  "properties" : {
    "template-rendering-intent" : "template"
  }
}
ENDCONTENT
    fi
done

echo "✅ Fixed $(ls -1d "$ASSETS_DIR"/icon_*.imageset | wc -l | tr -d ' ') icon imagesets"

