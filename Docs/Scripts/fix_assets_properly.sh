#!/bin/bash

PROJECT_ROOT="/Users/gabealves/Documents/Projects/X-Code/IG Sandbox/Instagram Sand-box v1"
ASSETS_DIR="$PROJECT_ROOT/Instagram Sand-box v1/Assets.xcassets"
SOURCE="$PROJECT_ROOT/Docs/assets"

echo "🔧 Fixing empty imagesets..."
echo ""

# Remove all empty imagesets
removed=0
for imageset in "$ASSETS_DIR"/{feed_,reel_,explore_}*.imageset; do
    if [ -d "$imageset" ]; then
        # Check if it has any image files
        count=$(find "$imageset" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | wc -l | tr -d ' ')
        if [ "$count" -eq 0 ]; then
            rm -rf "$imageset"
            removed=$((removed + 1))
        fi
    fi
done

echo "✅ Removed $removed empty imagesets"
echo ""

# Re-import only actual image files
echo "📸 Re-importing actual image files..."

# Feed posts - only images (skip videos)
feed_count=0
find "$SOURCE/Feed posts" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) 2>/dev/null | head -10 | while read img; do
    filename=$(basename "$img")
    name=$(echo "${filename%.*}" | sed 's/[^a-zA-Z0-9_]/_/g')
    imageset="$ASSETS_DIR/feed_$name.imageset"
    
    # Only create if doesn't already exist
    if [ ! -d "$imageset" ]; then
        mkdir -p "$imageset"
        cp "$img" "$imageset/$filename"
        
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
        feed_count=$((feed_count + 1))
    fi
done

# Reels - use Feed images as thumbnails since Reels has no images
reel_count=0
find "$SOURCE/Feed posts" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) 2>/dev/null | tail -10 | while read img; do
    filename=$(basename "$img")
    name=$(echo "${filename%.*}" | sed 's/[^a-zA-Z0-9_]/_/g')
    imageset="$ASSETS_DIR/reel_$name.imageset"
    
    mkdir -p "$imageset"
    cp "$img" "$imageset/$filename"
    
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
    reel_count=$((reel_count + 1))
done

echo "   Feed: Added $feed_count"
echo "   Reels: Added $reel_count"
echo ""

echo "✅ Asset fix complete!"
echo "   Feed: $(ls -1d "$ASSETS_DIR"/feed_*.imageset 2>/dev/null | wc -l | tr -d ' ') total"
echo "   Reels: $(ls -1d "$ASSETS_DIR"/reel_*.imageset 2>/dev/null | wc -l | tr -d ' ') total"
echo "   Explore: $(ls -1d "$ASSETS_DIR"/explore_*.imageset 2>/dev/null | wc -l | tr -d ' ') total"

