#!/bin/bash

PROJECT_ROOT="/Users/gabealves/Documents/Projects/X-Code/IG Sandbox/Instagram Sand-box v1"
ASSETS_CATALOG="$PROJECT_ROOT/Instagram Sand-box v1/Assets.xcassets"
SOURCE_ASSETS="$PROJECT_ROOT/Docs/assets"

echo "🧹 Cleaning old imagesets..."
rm -rf "$ASSETS_CATALOG"/avatar_*.imageset 2>/dev/null
rm -rf "$ASSETS_CATALOG"/post_*.imageset 2>/dev/null

echo "📸 Importing avatars..."
for avatar in "$SOURCE_ASSETS/avatars"/*; do
    if [ -f "$avatar" ] && [[ ! "$avatar" =~ \.DS_Store ]]; then
        filename=$(basename "$avatar")
        # Clean name for imageset
        name=$(echo "${filename%.*}" | sed 's/[^a-zA-Z0-9_]/_/g')
        imageset="$ASSETS_CATALOG/avatar_$name.imageset"
        mkdir -p "$imageset"
        
        cp "$avatar" "$imageset/$filename"
        
        cat > "$imageset/Contents.json" << EOF
{
  "images" : [
    {
      "filename" : "$filename",
      "idiom" : "universal",
      "scale" : "1x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF
    fi
done

echo "🖼️  Importing images..."
count=0
for image in "$SOURCE_ASSETS/images"/*; do
    if [ -f "$image" ] && [[ ! "$image" =~ \.DS_Store ]]; then
        filename=$(basename "$image")
        name=$(echo "${filename%.*}" | sed 's/[^a-zA-Z0-9_]/_/g')
        imageset="$ASSETS_CATALOG/post_$name.imageset"
        mkdir -p "$imageset"
        
        cp "$image" "$imageset/$filename"
        
        cat > "$imageset/Contents.json" << EOF
{
  "images" : [
    {
      "filename" : "$filename",
      "idiom" : "universal",
      "scale" : "1x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF
        count=$((count + 1))
    fi
done

echo "🎬 Importing icons (PNG with multiple scales)..."
# Import icons with proper @2x, @3x support
for icon_base in home direct explore profile reels new-post carousel heart comment share bookmark; do
    for variant in filled outline; do
        for size in 12 24; do
            base_name="${icon_base}-prism_${variant}_${size}"
            
            # Check if any files exist for this combo
            if ls "$SOURCE_ASSETS/icins/${base_name}"*.png 2>/dev/null | grep -q .; then
                imageset="$ASSETS_CATALOG/icon_${icon_base}_${variant}_${size}.imageset"
                mkdir -p "$imageset"
                
                # Copy all scale variants
                cp "$SOURCE_ASSETS/icins/${base_name}.png" "$imageset/" 2>/dev/null || true
                cp "$SOURCE_ASSETS/icins/${base_name}-2x.png" "$imageset/" 2>/dev/null || true
                cp "$SOURCE_ASSETS/icins/${base_name}-3x.png" "$imageset/" 2>/dev/null || true
                
                # Create Contents.json
                cat > "$imageset/Contents.json" << 'ICONEOF'
{
  "images" : [
    {
      "filename" : "BASEFILENAME.png",
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "filename" : "BASEFILENAME-2x.png",
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "filename" : "BASEFILENAME-3x.png",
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
ICONEOF
                # Replace placeholder
                sed -i '' "s/BASEFILENAME/${base_name}/g" "$imageset/Contents.json"
            fi
        done
    done
done

echo "✅ Import complete!"
echo "   Avatars: $(ls -1d "$ASSETS_CATALOG"/avatar_*.imageset 2>/dev/null | wc -l | tr -d ' ')"
echo "   Images: $(ls -1d "$ASSETS_CATALOG"/post_*.imageset 2>/dev/null | wc -l | tr -d ' ')"
echo "   Icons: $(ls -1d "$ASSETS_CATALOG"/icon_*.imageset 2>/dev/null | wc -l | tr -d ' ')"

