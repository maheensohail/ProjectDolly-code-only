#!/bin/bash

PROJECT_ROOT="/Users/gabealves/Documents/Projects/X-Code/IG Sandbox/Instagram Sand-box v1"
OLD_ASSETS="$PROJECT_ROOT/Instagram Sand-box v1/Assets.xcassets"
NEW_ASSETS="$PROJECT_ROOT/Instagram Sand-box v1/Assets_NEW.xcassets"
SOURCE="$PROJECT_ROOT/Docs/assets"

echo "🏗️  Creating fresh Assets.xcassets..."

# Create new catalog
rm -rf "$NEW_ASSETS"
mkdir -p "$NEW_ASSETS"

# Root Contents.json
cat > "$NEW_ASSETS/Contents.json" << 'EOF'
{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF

# Copy color sets from old
cp -R "$OLD_ASSETS"/IG*.colorset "$NEW_ASSETS/" 2>/dev/null || true
cp -R "$OLD_ASSETS"/AccentColor.colorset "$NEW_ASSETS/" 2>/dev/null || true
cp -R "$OLD_ASSETS"/AppIcon.appiconset "$NEW_ASSETS/" 2>/dev/null || true

# Add avatars
find "$SOURCE/avatars" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | while read avatar; do
    filename=$(basename "$avatar")
    name=$(echo "${filename%.*}" | sed 's/[^a-zA-Z0-9_]/_/g')
    
    imageset="$NEW_ASSETS/avatar_$name.imageset"
    mkdir -p "$imageset"
    cp "$avatar" "$imageset/$filename"
    
    cat > "$imageset/Contents.json" << IMGEOF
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
IMGEOF
done

# Add images (only first 50 to keep build fast)
find "$SOURCE/images" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | head -50 | while read image; do
    filename=$(basename "$image")
    name=$(echo "${filename%.*}" | sed 's/[^a-zA-Z0-9_]/_/g')
    
    imageset="$NEW_ASSETS/post_$name.imageset"
    mkdir -p "$imageset"
    cp "$image" "$imageset/$filename"
    
    cat > "$imageset/Contents.json" << IMGEOF2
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
IMGEOF2
done

# Add essential icons with @2x and @3x
for variant in filled outline; do
    for icon in home reels direct explore profile; do
        base_name="${icon}-prism_${variant}_24"
        imageset="$NEW_ASSETS/icon_${icon}_${variant}_24.imageset"
        
        if [ -f "$SOURCE/icins/${base_name}-2x.png" ]; then
            mkdir -p "$imageset"
            cp "$SOURCE/icins/${base_name}-2x.png" "$imageset/" 2>/dev/null
            cp "$SOURCE/icins/${base_name}-3x.png" "$imageset/" 2>/dev/null
            
            cat > "$imageset/Contents.json" << ICONEOF
{
  "images" : [
    {
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "filename" : "${base_name}-2x.png",
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "filename" : "${base_name}-3x.png",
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
        fi
    done
done

# Add action icons
for icon in new-post heart comment share bookmark carousel; do
    for variant in outline filled; do
        base_name="${icon}-prism_${variant}_24"
        
        if [ -f "$SOURCE/icins/${base_name}-2x.png" ]; then
            imageset="$NEW_ASSETS/icon_${icon}_${variant}_24.imageset"
            mkdir -p "$imageset"
            cp "$SOURCE/icins/${base_name}-2x.png" "$imageset/" 2>/dev/null
            cp "$SOURCE/icins/${base_name}-3x.png" "$imageset/" 2>/dev/null
            
            cat > "$imageset/Contents.json" << ICONEOF2
{
  "images" : [
    {
      "idiom" : "universal",
      "scale" : "1x"
    },
    {
      "filename" : "${base_name}-2x.png",
      "idiom" : "universal",
      "scale" : "2x"
    },
    {
      "filename" : "${base_name}-3x.png",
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
ICONEOF2
        fi
    done
done

echo "🔄 Swapping catalogs..."
rm -rf "$OLD_ASSETS"
mv "$NEW_ASSETS" "$OLD_ASSETS"

echo "✅ Fresh Assets.xcassets created!"
echo "   Avatars: $(ls -1d "$OLD_ASSETS"/avatar_*.imageset 2>/dev/null | wc -l | tr -d ' ')"
echo "   Images: $(ls -1d "$OLD_ASSETS"/post_*.imageset 2>/dev/null | wc -l | tr -d ' ')"
echo "   Icons: $(ls -1d "$OLD_ASSETS"/icon_*.imageset 2>/dev/null | wc -l | tr -d ' ')"

