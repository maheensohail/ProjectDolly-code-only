#!/bin/bash

# Create AlbumArt directory
mkdir -p "Instagram Sand-box v1/Resources/AlbumArt"

cd "Instagram Sand-box v1/Resources/AlbumArt"

echo "Downloading album art for popular songs..."

# Anti-Hero by Taylor Swift
curl -L "https://upload.wikimedia.org/wikipedia/en/b/b6/Taylor_Swift_-_Midnights.png" -o "album-antihero.jpg" 2>/dev/null || echo "Failed: Anti-Hero"

# Flowers by Miley Cyrus
curl -L "https://upload.wikimedia.org/wikipedia/en/7/79/Miley_Cyrus_-_Endless_Summer_Vacation.png" -o "album-flowers.jpg" 2>/dev/null || echo "Failed: Flowers"

# Vampire by Olivia Rodrigo
curl -L "https://upload.wikimedia.org/wikipedia/en/6/64/Olivia_Rodrigo_-_Guts.png" -o "album-vampire.jpg" 2>/dev/null || echo "Failed: Vampire"

# Paint The Town Red by Doja Cat
curl -L "https://upload.wikimedia.org/wikipedia/en/4/4a/Doja_Cat_-_Scarlet.png" -o "album-paintthetown.jpg" 2>/dev/null || echo "Failed: Paint The Town Red"

# Cruel Summer by Taylor Swift
curl -L "https://upload.wikimedia.org/wikipedia/en/c/cd/Taylor_Swift_-_Lover.png" -o "album-cruelsummer.jpg" 2>/dev/null || echo "Failed: Cruel Summer"

# Snooze by SZA
curl -L "https://upload.wikimedia.org/wikipedia/en/8/8c/SZA_-_SOS.png" -o "album-snooze.jpg" 2>/dev/null || echo "Failed: Snooze"

# Last Night by Morgan Wallen
curl -L "https://upload.wikimedia.org/wikipedia/en/e/e8/Morgan_Wallen_-_One_Thing_at_a_Time.png" -o "album-lastnight.jpg" 2>/dev/null || echo "Failed: Last Night"

# Calm Down by Rema
curl -L "https://upload.wikimedia.org/wikipedia/en/1/1b/Rema_-_Rave_%26_Roses.png" -o "album-calmdown.jpg" 2>/dev/null || echo "Failed: Calm Down"

# People by Libianca
curl -L "https://i.scdn.co/image/ab67616d0000b2735f3ede7a1c690c9427bd59bf" -o "album-people.jpg" 2>/dev/null || echo "Failed: People"

# Die For You by The Weeknd
curl -L "https://upload.wikimedia.org/wikipedia/en/1/16/The_Weeknd_-_Starboy.png" -o "album-dieforyou.jpg" 2>/dev/null || echo "Failed: Die For You"

echo "Download complete. Converting to smaller sizes..."

# Convert and resize if needed (using sips on macOS)
for file in *.jpg *.png; do
    if [ -f "$file" ]; then
        sips -Z 400 "$file" --out "${file%.*}.jpg" 2>/dev/null
    fi
done

echo "Album art ready!"
ls -lh

