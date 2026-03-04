#!/bin/bash

PROJECT_ROOT="/Users/gabealves/Documents/Projects/X-Code/IG Sandbox/Instagram Sand-box v1"
OLD_ASSETS="$PROJECT_ROOT/Instagram Sand-box v1/Assets.xcassets"
NEW_ASSETS="$PROJECT_ROOT/Instagram Sand-box v1/Assets_NEW.xcassets"
SOURCE="$PROJECT_ROOT/Docs/assets"

echo "🏗️  REBUILDING ASSETS FROM SCRATCH..."
echo ""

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

echo "✅ Created fresh catalog"

# Copy color sets from old
cp -R "$OLD_ASSETS"/IG*.colorset "$NEW_ASSETS/" 2>/dev/null
cp -R "$OLD_ASSETS"/AccentColor.colorset "$NEW_ASSETS/" 2>/dev/null
cp -R "$OLD_ASSETS"/AppIcon.appiconset "$NEW_ASSETS/" 2>/dev/null
echo "✅ Preserved color sets and app icon"

# Function to create imageset
create_imageset() {
    local source_file="$1"
    local prefix="$2"
    local target_dir="$3"
    
    filename=$(basename "$source_file")
    ext="${filename##*.}"
    name="${filename%.*}"
    safe_name=$(echo "$name" | sed 's/[^a-zA-Z0-9_]/_/g')
    
    imageset="$target_dir/${prefix}${safe_name}.imageset"
    mkdir -p "$imageset"
    cp "$source_file" "$imageset/$filename"
    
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
    
    echo "${prefix}${safe_name}"
}

# Import avatars
echo ""
echo "📸 Importing avatars..."
avatar_count=0
find "$SOURCE/avatars" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | while read avatar; do
    create_imageset "$avatar" "avatar_" "$NEW_ASSETS" > /dev/null
    avatar_count=$((avatar_count + 1))
done
avatar_count=$(find "$NEW_ASSETS" -name "avatar_*.imageset" | wc -l | tr -d ' ')
echo "   ✅ Imported $avatar_count avatars"

# Import Feed posts (mix of images and videos - first 10 total)
echo ""
echo "🖼️  Importing Feed posts (10 mixed)..."
feed_count=0
find "$SOURCE/Feed posts" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.mp4" \) | head -10 | while read post; do
    create_imageset "$post" "feed_" "$NEW_ASSETS" > /dev/null
    feed_count=$((feed_count + 1))
done
feed_count=$(find "$NEW_ASSETS" -name "feed_*.imageset" | wc -l | tr -d ' ')
echo "   ✅ Imported $feed_count feed posts"

# Import Reels (videos only - first 10)
echo ""
echo "🎬 Importing Reels (10 videos)..."
reel_count=0
find "$SOURCE/Reels" -type f -iname "*.mp4" | head -10 | while read reel; do
    create_imageset "$reel" "reel_" "$NEW_ASSETS" > /dev/null
    reel_count=$((reel_count + 1))
done
reel_count=$(find "$NEW_ASSETS" -name "reel_*.imageset" | wc -l | tr -d ' ')
echo "   ✅ Imported $reel_count reels"

# Import Explore (remaining from both Feed and Reels, avoiding dupes - enough for 2 scrolls)
echo ""
echo "🔍 Importing Explore grid (60 items for 2 scrolls)..."
explore_count=0

# Get items already used (first 10 from each)
feed_used=$(find "$SOURCE/Feed posts" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.mp4" \) | head -10)
reel_used=$(find "$SOURCE/Reels" -type f -iname "*.mp4" | head -10)

# Get remaining feed items (skip first 10)
find "$SOURCE/Feed posts" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.mp4" \) | tail -n +11 | head -30 | while read explore; do
    create_imageset "$explore" "explore_" "$NEW_ASSETS" > /dev/null
    explore_count=$((explore_count + 1))
done

# Get remaining reel items (skip first 10)
find "$SOURCE/Reels" -type f -iname "*.mp4" | tail -n +11 | head -30 | while read explore; do
    create_imageset "$explore" "explore_" "$NEW_ASSETS" > /dev/null
    explore_count=$((explore_count + 1))
done

explore_count=$(find "$NEW_ASSETS" -name "explore_*.imageset" | wc -l | tr -d ' ')
echo "   ✅ Imported $explore_count explore items"

# Import essential icons
echo ""
echo "🎨 Importing icons..."
icon_count=0

for variant in filled outline; do
    for icon in home reels direct explore profile; do
        base_name="${icon}-prism_${variant}_24"
        
        if [ -f "$SOURCE/icins/${base_name}-2x.png" ]; then
            imageset="$NEW_ASSETS/icon_${icon}_${variant}_24.imageset"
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
            icon_count=$((icon_count + 1))
        fi
    done
done

# Action icons
for icon in new-post heart-noshadow comment share bookmark carousel; do
    for variant in outline filled; do
        if [ "$icon" = "heart-noshadow" ]; then
            base_name="${icon}_${variant}_44"
            size="44"
        else
            base_name="${icon}-prism_${variant}_24"
            size="24"
        fi
        
        if [ -f "$SOURCE/icins/${base_name}-2x.png" ]; then
            safe_icon=$(echo "$icon" | sed 's/-noshadow//g')
            imageset="$NEW_ASSETS/icon_${safe_icon}_${variant}_${size}.imageset"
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
            icon_count=$((icon_count + 1))
        fi
    done
done

echo "   ✅ Imported $icon_count icon sets"

# Copy videos to project (Reels only)
echo ""
echo "🎬 Copying Reel videos to project..."
VIDEO_DIR="$PROJECT_ROOT/Instagram Sand-box v1/Videos"
mkdir -p "$VIDEO_DIR"
rm -f "$VIDEO_DIR"/*.mp4 2>/dev/null

find "$SOURCE/Reels" -type f -iname "*.mp4" | head -10 | while read video; do
    cp "$video" "$VIDEO_DIR/"
done

video_count=$(ls "$VIDEO_DIR"/*.mp4 2>/dev/null | wc -l | tr -d ' ')
echo "   ✅ Copied $video_count videos"

# Swap catalogs
echo ""
echo "🔄 Swapping catalogs..."
rm -rf "$OLD_ASSETS"
mv "$NEW_ASSETS" "$OLD_ASSETS"

echo ""
echo "=" * 70
echo "✅ ASSET REBUILD COMPLETE!"
echo "=" * 70
echo ""
echo "📊 FINAL COUNTS:"
echo "   Avatars:  $(ls -1d "$OLD_ASSETS"/avatar_*.imageset 2>/dev/null | wc -l | tr -d ' ')"
echo "   Feed:     $(ls -1d "$OLD_ASSETS"/feed_*.imageset 2>/dev/null | wc -l | tr -d ' ')"
echo "   Reels:    $(ls -1d "$OLD_ASSETS"/reel_*.imageset 2>/dev/null | wc -l | tr -d ' ')"
echo "   Explore:  $(ls -1d "$OLD_ASSETS"/explore_*.imageset 2>/dev/null | wc -l | tr -d ' ')"
echo "   Icons:    $(ls -1d "$OLD_ASSETS"/icon_*.imageset 2>/dev/null | wc -l | tr -d ' ')"
echo "   Videos:   $video_count (in Videos/)"
echo ""

