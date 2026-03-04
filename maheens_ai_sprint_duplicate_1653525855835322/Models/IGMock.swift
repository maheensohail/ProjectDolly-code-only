//
//  IGMock.swift
//  Project Dolly
//
//  Mock data using correct Resources structure
//  - Resources/Avatars: account photos (user avatars)
//  - Resources/Photos: feed post media
//  - Resources/Videos: reels and explore videos
//  - Resources/self-profile: profile tab content
//

import Foundation

// Models are now imported from separate files:
// - Models/User/IGUser.swift
// - Models/Post/IGPost.swift  
// - Models/Comment/IGComment.swift

enum IGMock {
    // Avatars for account photos (Resources/Avatars)
    private static let avatarNames = [
        "avatar_1.png",
        "avatar_2.png",
        "avatar_3.png",
        "avatar_4.png",
        "avatar_5.png",
        "avatar_6.png",
        "avatar_7.png",
        "avatar_8.png",
        "avatar_9.png",
        "avatar_10.png",
        "avatar_11.png",
        "avatar_12.png",
        "avatar_13.png",
        "avatar_14.png",
        "avatar_16.png",
        "avatar_17.png",
        "avatar_18.png",
        "avatar_19.png",
        "avatar_20.png",
        "avatar_olivia rodrigo.png",
    ]
    
    // Photos for feed posts (Resources/Photos) - exact filenames from bundle
    private static let feedPhotoNames = [
        "267342635_437536087830813_2715798423668774007_n.jpg",
        "317710637_136073222580476_8598646319782590937_n.jpg",
        "40388181_256754158500798_3873578204324994269_n.jpg",
        "73268069_2243465232617547_6198630386451773180_n.jpg",
        "74673906_2461464443980154_4731645906830971119_n copy.jpg",
        "74673906_2461464443980154_4731645906830971119_n.jpg",
        "ATLStillRoswellHouseIntEileenPortrait20_Instagram_Various_Toolkit_None_O.jpg",
        "ATXStillFarmfieldLaying04_Instagram_Various_Toolkit_None_O.jpg",
        "ATXStillRanchOutdoor117_Instagram_Various_Toolkit_None_O.jpg",
        "ATXStillStacyParkCreek9_Instagram_Various_Toolkit_None_O.jpg",
        "ATXStillTopNotchGirlsDuo9_Instagram_Various_Toolkit_None_O.jpg",
        "EshnaGoenkaMumbaiStill34_Instagram_Various_Toolkit_None_O.png",
        "IGC_Austin23_LockhartCityPark_SkatePark_001714.jpg",
        "IGC_Tokyo_23_12350.jpg",
        "IGC_Tokyo_23_9862 (1).jpg",
        "IGC_Tokyo_23_indoor_arcade-11392.jpg",
        "malika_favre_720x720.jpg",
        "NYStillPinkBedroomSelfiesOnBedS1e_Instagram_Various_Toolkit_None_O.jpg",
        "267342635_437536087830813_2715798423668774007_n copy.jpg",
    ]
    
    // Carousel bundles (Resources/Carousels)
    private static let carouselBundles: [[String]] = [
        ["carousel0-a.jpg", "carousel0-b.jpg", "carousel0-c.jpg"],
        ["Carousel1_a.jpg", "Carousel1_b.jpg", "Carousel1_c.jpg", "Carousel1_d.jpg"],
        ["carousel2-a.jpg", "carousel2-b.jpg"]
    ]
    
    // Videos for feed reels (Resources/Videos) - unique from Reels tab
    private static let feedVideoNames = [
        "skateboard.mp4",  // verified
        "wings.mov",
        "jeans.mp4",  // verified
        "temi-cooker2.mp4",  // verified
        "Bom%20dia!!%20%20%23ipanema_cool.mp4",  // verified (URL encoded)
        "293299287_3126656920919225_8048231615677783792_n.mp4",  // verified
        "323460415_1200277817290597_4750685813364984525_n.mp4",  // verified
        "319607290_3635430816684494_8831070310887313_n.mp4",  // verified
        "10000000_150463294499977_6337969244571953747_n.mp4",  // verified
        "53004944_958030525122164_3803801817327278020_n.mp4",  // verified
        "323733881_422433163367856_8964656537539701870_n.mp4",  // verified
        "ATXBonfireGeneral_Instagram_Various_Toolkit_None_O.mp4",  // verified
    ]
    
    // Videos that should have verified accounts (by index in feedVideoNames)
    private static let feedVideoVerifiedIndices: Set<Int> = [0, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]  // All except wings.mov (index 1)
    
    // Videos for Reels tab (Resources/Videos)
    private static let reelVideoNames = [
        "53004944_958030525122164_3803801817327278020_n.mp4",
        "10000000_150463294499977_6337969244571953747_n.mp4",
        "10000000_1721437114957856_4895850297601848341_n.mp4",
        "10000000_175395188307683_7132346505075749765_n.mp4",
        "10000000_525877243077643_3758836742167052861_n (1).mp4",
        "10000000_541936494568013_922900229778973585_n.mp4",
        "10000000_607397827492947_1529175116088903213_n (1).mp4",
        "121402248_700129328221390_55282362582787038_n.mp4",
        "242475197_390979369218666_8954273092999516956_n.mp4",
        "257862249_424312465943437_7488479108237085775_n (1).mp4",
        "279970938_526340325799966_2692688267258140907_n.mp4",
        "293299287_3126656920919225_8048231615677783792_n.mp4",
        "319607290_3635430816684494_8831070310887313_n.mp4",
        "323460415_1200277817290597_4750685813364984525_n.mp4",
        "323733881_422433163367856_8964656537539701870_n.mp4",
        "skateboard.mp4",
        "skatergirl_part4.mp4",
        "cariuma_skatergirl.mp4",
    ]
    
    // Videos for Explore grid (Resources/Videos - all videos, different order than reels)
    // Start with different videos so first few aren't obvious reels dupes
    private static let exploreVideoNames = [
        "ATXBonfireGeneral_Instagram_Various_Toolkit_None_O.mp4",
        "cookies.mp4",
        "fashion .mp4",
        "holi.mp4",
        "post-malone.mp4",
        "reels 2.mp4",
        "reels 5.mp4",
        "serena.mp4",
        "temi-cooker2.mp4",
        "242475197_390979369218666_8954273092999516956_n.mp4",
        "257862249_424312465943437_7488479108237085775_n (1).mp4",
        "279970938_526340325799966_2692688267258140907_n.mp4",
        "293299287_3126656920919225_8048231615677783792_n.mp4",
        "319607290_3635430816684494_8831070310887313_n.mp4",
        "323460415_1200277817290597_4750685813364984525_n.mp4",
        "323733881_422433163367856_8964656537539701870_n.mp4",
        "53004944_958030525122164_3803801817327278020_n.mp4",
        "10000000_150463294499977_6337969244571953747_n.mp4",
        "10000000_1721437114957856_4895850297601848341_n.mp4",
        "10000000_175395188307683_7132346505075749765_n.mp4",
        "10000000_525877243077643_3758836742167052861_n (1).mp4",
        "10000000_541936494568013_922900229778973585_n.mp4",
        "10000000_607397827492947_1529175116088903213_n (1).mp4",
        "121402248_700129328221390_55282362582787038_n.mp4",
    ]
    
    // Self-profile images (Resources/self-profile)
    private static let selfProfileImages = [
        "1.png",
        "2.png",
        "3.png",
        "4.png",
        "5.png",
        "6.png",
        "7.png",
        "8.png",
        "9.png",
        "10.png",
        "11.png",
        "12.png",
    ]
    
    // Realistic usernames - personal accounts and creators (not businesses)
    static let users: [IGUser] = {
        var userList: [IGUser] = []
        let usernames = [
            "alex_anyways", "goldenhourvibes", "urbanexplorer", "wildandwondrous",
            "olivia.creates", "sammy.wanderlust", "jess.wandering", "mike_chen",
            "styled.by.sofia", "storyspinner", "sarah.explores", "emma.lately",
            "tyler_shoots", "mia.visuals", "ryan.frames", "josh.traveling",
            "maya.creates", "peakseeker", "noah.captures", "chris.outdoors"
        ]
        // 20% of users verified (4 out of 20) - creators only
        let verifiedIndices: Set<Int> = [4, 5, 8, 13]
        // 50% of users have stories (10 out of 20) - more prevalent in Reels
        let hasStoryIndices: Set<Int> = [1, 2, 3, 6, 7, 9, 11, 14, 16, 17]
        
        for (index, username) in usernames.enumerated() {
            let avatar = avatarNames[index % avatarNames.count]
            userList.append(IGUser(
                username: username,
                avatarImage: avatar,
                isVerified: verifiedIndices.contains(index),
                hasStory: hasStoryIndices.contains(index)
            ))
        }
        
        return userList
    }()
    
    // Helper: Generate tagged accounts for the first post (always returns tags)
    private static func generateTaggedAccountsForFirstPost() -> UASAttribution {
        // Always generate 3 tags for the first post
        var taggedUsers: [UASAttributionItem] = []
        
        // Use specific users for first post (predictable)
        let userIndices = [1, 4, 7]  // 3 specific users
        for index in userIndices {
            let user = users[index]
            taggedUsers.append(.accountTag(
                username: user.username,
                displayName: user.username.capitalized.replacingOccurrences(of: "_", with: " ").replacingOccurrences(of: ".", with: " "),
                avatarImage: user.avatarImage,
                isVerified: user.isVerified
            ))
        }
        
        return UASAttribution(type: .accounts, items: taggedUsers)
    }
    
    // Helper: Generate tagged accounts for UAS
    // Returns attribution with 2-6 tagged accounts
    // seed: deterministic seed for variation (use post index)
    // percentage: likelihood of having tags (50 for all post types, 0 for ads)
    private static func generateTaggedAccounts(seed: Int, percentage: Int) -> UASAttribution? {
        // Skip if percentage is 0 (ads)
        guard percentage > 0 else { return nil }
        
        // Use a better hash to distribute tags more evenly
        // Multiply by large prime to spread the values
        let hashValue = abs((seed * 2654435761) % 100)
        
        // Check if this post gets tagged accounts based on percentage
        guard hashValue < percentage else { return nil }
        
        // Determine number of tagged accounts (2-6)
        // Distribution: 20% get 2 tags, 25% get 3 tags, 25% get 4 tags, 20% get 5 tags, 10% get 6 tags
        let countDistribution = hashValue % 100
        let tagCount: Int
        if countDistribution < 20 {  // 20% have 2 tags
            tagCount = 2
        } else if countDistribution < 45 {  // 25% have 3 tags
            tagCount = 3
        } else if countDistribution < 70 {  // 25% have 4 tags
            tagCount = 4
        } else if countDistribution < 90 {  // 20% have 5 tags
            tagCount = 5
        } else {  // 10% have 6 tags
            tagCount = 6
        }
        
        // Select random users for tagging
        var taggedUsers: [UASAttributionItem] = []
        var usedIndices = Set<Int>()
        
        for _ in 0..<tagCount {
            var userIndex = (hashValue + taggedUsers.count * 7) % users.count
            // Ensure no duplicates
            while usedIndices.contains(userIndex) {
                userIndex = (userIndex + 1) % users.count
            }
            usedIndices.insert(userIndex)
            
            let user = users[userIndex]
            taggedUsers.append(.accountTag(
                username: user.username,
                displayName: user.username.capitalized.replacingOccurrences(of: "_", with: " ").replacingOccurrences(of: ".", with: " "),
                avatarImage: user.avatarImage,
                isVerified: user.isVerified
            ))
        }
        
        return UASAttribution(type: .accounts, items: taggedUsers)
    }
    
    // Popular songs for Reels (using Instagram's taxonomy)
    // Matched with real album art from Resources/AlbumArt
    private static let reelsSongs: [(name: String, artist: String, albumArt: String)] = [
        ("Vampire", "Olivia Rodrigo", "album-olivia rodrigo.png"),
        ("Espresso", "Sabrina Carpenter", "album-sabrina carpenter.jpeg"),
        ("Lover", "Taylor Swift", "album-taylor swift.png"),
        ("One Dance", "Drake", "album-drake.avif"),
        ("good 4 u", "Olivia Rodrigo", "album-olivia rodrigo.png"),
        ("HUMBLE.", "Kendrick Lamar", "album-kendrick lamar.png"),
        ("Houdini", "Dua Lipa", "album-dua lipa.png"),
        ("Blinding Lights", "The Weeknd", "album-the weekend.jpg"),
        ("Mr. Brightside", "The Killers", "album-the killers.png"),
        ("Smells Like Teen Spirit", "Nirvana", "album-nirvana.jpeg"),
        ("I Miss You", "blink-182", "album-blink182.jpg.webp"),
        ("High Hopes", "Panic! at the Disco", "album-panic at the disco.jpeg"),
        ("Wish You Were Here", "Pink Floyd", "album-pink floyd.png"),
        ("Starman", "David Bowie", "album-david bowie.jpg"),
        ("Paint It Black", "The Rolling Stones", "album-rolling-stones.jpg.webp"),
        ("The Adults Are Talking", "The Strokes", "album-the strokes.jpg"),
        ("Amar e Mudar", "Ana Vitória", "album-ana vitoria.jpeg")
    ]
    
    // Locations for photo/carousel posts
    private static let locations = [
        "Brooklyn, New York",
        "Los Angeles, CA",
        "Tokyo, Japan",
        "Paris, France",
        "Austin, Texas",
        "London, England",
        "Barcelona, Spain",
        "Miami Beach, FL",
        "Portland, Oregon",
        "Berlin, Germany",
        "Copenhagen, Denmark",
        "Mexico City, Mexico",
        "Vancouver, Canada",
        "Sydney, Australia",
        "São Paulo, Brazil"
    ]
    
    // Partnership accounts for branded content (no @ symbol)
    private static let partnershipAccounts = [
        "nike",
        "apple",
        "patagonia",
        "spotify",
        "airbnb",
        "adobe",
        "sonyphotography",
        "redbull"
    ]
    
    // Ad content from Resources/Ads folder (files are copied to bundle root)
    private static let adNikeCarousel = [
        "nike-carousel-1.jpg.webp",
        "nike-carousel-2.jpg.webp",
        "nike-carousel-3.jpg.webp",
        "nike-carousel-4.jpg.webp"
    ]
    private static let adConverseVideo = "Converse-reel.mp4"
    private static let adClubMonacoImage = "club-monaco-image.jpg"
    private static let adAppleVideo = "apple-reel.mp4"
    
    // Brand account info
    private static let brandNike = IGUser(username: "nike", avatarImage: "nike-account.jpg", isVerified: true, hasStory: false)
    private static let brandConverse = IGUser(username: "converse", avatarImage: "converse-account.png", isVerified: true, hasStory: false)
    private static let brandClubMonaco = IGUser(username: "clubmonaco", avatarImage: "club-monaco-account.png", isVerified: true, hasStory: false)
    private static let brandApple = IGUser(username: "apple", avatarImage: "apple-account.jpg", isVerified: true, hasStory: false)
    
    // Ad captions
    private static let adCaptions = [
        "nike": "Move to your own rhythm. Discover the latest in performance innovation.",
        "converse": "Express yourself. New styles dropping now.",
        "clubmonaco": "Elevated essentials for every season. Shop the collection.",
        "apple": "The most personal device, now even more powerful. Explore iPhone 16 Pro."
    ]
    
    // Realistic captions for feed posts - diverse lengths (short to long)
    private static let feedCaptions = [
        "golden hour magic ✨",  // Short - 1 line
        "Found this hidden gem downtown and had to capture it before the light faded. Sometimes the best moments are the unplanned ones 📍",  // Long - needs expansion
        "Living for these moments",  // Short - 1 line
        "Sunday reset vibes 🌿 Taking time to slow down and appreciate the little things that make life beautiful. Grateful for quiet mornings like these.",  // Long - needs expansion
        "New perspective, same love for this city",  // Medium - might fit 1 line
        "Can't believe this view is real. Been chasing this spot for months and it finally worked out. The hike was worth every step 🏔️",  // Long - needs expansion
        "Making memories one adventure at a time 🌎",  // Medium - might fit 1 line
        "Stopped in my tracks for this one",  // Short - 1 line
        "Energy is everything ⚡️ Surrounding yourself with the right people and places makes all the difference. Here's to more days that feel like this.",  // Long - needs expansion
        "Little moments, big feelings",  // Short - 1 line
        "Grateful for days like these 🙏",  // Short - 1 line
        "Finding beauty in the everyday moments. It's wild how a simple walk can turn into something memorable when you're present enough to notice 🌸",  // Long - needs expansion
        "This is what happiness looks like",  // Medium - might fit 1 line
        "No filter needed for this view honestly. Mother nature was showing off today and I'm not complaining at all 🌅",  // Long - needs expansion
        "Pure joy right here 💫"  // Short - 1 line
    ]
    
    // Feed posts (photos from Resources/Photos)
    // Skip index 0 (alex_anyways) for feed posts
    // Use DIFFERENT users than stories (start further ahead)
    static let feedPosts: [IGPost] = {
        var posts: [IGPost] = []
        var usedUserIndices = Set<Int>([0])  // Never use alex_anyways
        
        // Helper to create a post
        func createPost(user: IGUser, image: String? = nil, videoName: String? = nil, carouselImages: [String]? = nil, caption: String) -> IGPost {
            let likedByCount = Int.random(in: 2...3)
            var likedBy: [String] = []
            var likedByIndices = Set<Int>()
            while likedBy.count < likedByCount {
                let randomIndex = Int.random(in: 1..<users.count)
                if !likedByIndices.contains(randomIndex) {
                    likedBy.append(users[randomIndex].username)
                    likedByIndices.insert(randomIndex)
                }
            }
            
            let facePileCount = Int.random(in: 1...3)
            var facePileAvatars: [String] = []
            var facePileIndices = Set<Int>()
            while facePileAvatars.count < facePileCount {
                let randomIndex = Int.random(in: 0..<avatarNames.count)
                if !facePileIndices.contains(randomIndex) {
                    facePileAvatars.append(avatarNames[randomIndex])
                    facePileIndices.insert(randomIndex)
                }
            }
            
            return IGPost(
                user: user,
                coCreator: nil,
                image: image,
                videoName: videoName,
                carouselImages: carouselImages,
                caption: caption,
                likes: Int.random(in: 824...28453),
                likedBy: likedBy,
                comments: Int.random(in: 12...892),
                shares: Int.random(in: 3...156),
                facePileAvatars: facePileAvatars,
                audioName: nil,
                audioArtist: nil,
                albumArt: nil,
                contextualSubstrings: [],
                isSuggested: false,
                isSponsored: false,
                ctaText: nil,
                uasAttribution: nil
            )
        }
        
        // Mix of photos, videos, carousels, and ads - 25 posts total
        // 12 videos, 5 carousels, 5 photos, 4 ads
        let totalPosts = 26
        
        // Ad positions (evenly spaced throughout feed)
        let adPositions: [Int: String] = [
            3: "apple",         // Video ad near top (position 3-4)
            7: "clubmonaco",    // Photo ad early-mid
            12: "converse",     // Video ad mid
            19: "nike"          // Carousel ad toward end
        ]
        var photoIndex = 0
        var videoIndex = 0
        var carouselIndex = 0
        let maxCarousels = 3  // Only 3 carousels available
        
        // Get verified user indices for video posts
        let verifiedUserIndices = users.enumerated().compactMap { $0.element.isVerified ? $0.offset : nil }.filter { $0 != 0 }
        let unverifiedUserIndices = users.enumerated().compactMap { !$0.element.isVerified && $0.offset != 0 ? $0.offset : nil }
        
        for i in 0..<totalPosts {
            // Check if this position is an ad
            if let adBrand = adPositions[i] {
                // Create sponsored ad post
                let sponsoredSubstring = ContextualSubstring(
                    type: .sponsored,
                    text: "Sponsored",
                    icon: nil
                )
                
                var adPost: IGPost
                switch adBrand {
                case "nike":
                    adPost = IGPost(
                        user: brandNike,
                        coCreator: nil,
                        image: nil,
                        videoName: nil,
                        carouselImages: adNikeCarousel,
                        caption: adCaptions["nike"]!,
                        likes: Int.random(in: 15000...85000),
                        likedBy: [users[1].username, users[3].username],
                        comments: Int.random(in: 500...3500),
                        shares: Int.random(in: 200...1500),
                        facePileAvatars: [avatarNames[0], avatarNames[2]],
                        audioName: nil,
                        audioArtist: nil,
                        albumArt: nil,
                        contextualSubstrings: [sponsoredSubstring],
                        isSuggested: false,
                        isSponsored: true,
                        ctaText: "Shop Now",
                        uasAttribution: nil
                    )
                case "converse":
                    adPost = IGPost(
                        user: brandConverse,
                        coCreator: nil,
                        image: nil,
                        videoName: adConverseVideo,
                        carouselImages: nil,
                        caption: adCaptions["converse"]!,
                        likes: Int.random(in: 12000...75000),
                        likedBy: [users[2].username, users[4].username],
                        comments: Int.random(in: 400...2800),
                        shares: Int.random(in: 150...1200),
                        facePileAvatars: [avatarNames[1], avatarNames[3]],
                        audioName: nil,
                        audioArtist: nil,
                        albumArt: nil,
                        contextualSubstrings: [sponsoredSubstring],
                        isSuggested: false,
                        isSponsored: true,
                        ctaText: "Shop Now",
                        uasAttribution: nil
                    )
                case "clubmonaco":
                    adPost = IGPost(
                        user: brandClubMonaco,
                        coCreator: nil,
                        image: adClubMonacoImage,
                        videoName: nil,
                        carouselImages: nil,
                        caption: adCaptions["clubmonaco"]!,
                        likes: Int.random(in: 8000...45000),
                        likedBy: [users[5].username, users[7].username],
                        comments: Int.random(in: 300...1800),
                        shares: Int.random(in: 100...800),
                        facePileAvatars: [avatarNames[4], avatarNames[5]],
                        audioName: nil,
                        audioArtist: nil,
                        albumArt: nil,
                        contextualSubstrings: [sponsoredSubstring],
                        isSuggested: false,
                        isSponsored: true,
                        ctaText: "Shop Now",
                        uasAttribution: nil
                    )
                case "apple":
                    adPost = IGPost(
                        user: brandApple,
                        coCreator: nil,
                        image: nil,
                        videoName: adAppleVideo,
                        carouselImages: nil,
                        caption: adCaptions["apple"]!,
                        likes: Int.random(in: 25000...120000),
                        likedBy: [users[8].username, users[10].username],
                        comments: Int.random(in: 800...5000),
                        shares: Int.random(in: 400...2500),
                        facePileAvatars: [avatarNames[6], avatarNames[7]],
                        audioName: nil,
                        audioArtist: nil,
                        albumArt: nil,
                        contextualSubstrings: [sponsoredSubstring],
                        isSuggested: false,
                        isSponsored: true,
                        ctaText: "Learn More",
                        uasAttribution: nil
                    )
                default:
                    continue
                }
                
                posts.append(adPost)
                continue
            }
            
            // Regular content posts
            // Custom order for organic posts (prioritizing videos):
            // 0: Carousel
            // 1: Photo (specific)
            // 2: Video
            // 3: Carousel
            // 4: Photo (suggested)
            // 6: Carousel
            // 7: Photo
            // 8: Video
            // 9: Carousel
            // 10: Video
            // 11: Photo
            // 13: Carousel
            // 14: Video
            // 15: Video
            // 16: Photo
            // 17: Video
            // 18: Video
            // 20-24: Videos
            
            // Determine user (verified for video posts that need it)
            var userIndex: Int
            let isVideo = (i == 2 || i == 8 || i == 10 || i >= 14)  // Video positions (excluding ad positions)
            
            if isVideo && videoIndex < feedVideoNames.count {
                // Check if this video needs a verified user
                let needsVerified = feedVideoVerifiedIndices.contains(videoIndex)
                if needsVerified && !verifiedUserIndices.isEmpty {
                    userIndex = verifiedUserIndices[videoIndex % verifiedUserIndices.count]
                } else if !unverifiedUserIndices.isEmpty {
                    userIndex = unverifiedUserIndices.count > 0 ? unverifiedUserIndices[videoIndex % max(1, unverifiedUserIndices.count)] : 1
                } else {
                    userIndex = (i + 10) % users.count
                    if userIndex == 0 { userIndex = 1 }
                }
            } else {
                // Non-video posts: use any user
                userIndex = (i + 10) % users.count
                while usedUserIndices.contains(userIndex) || userIndex == 0 {
                    userIndex = (userIndex + 1) % users.count
                    if userIndex == 0 { userIndex = 1 }
                }
            }
            
            usedUserIndices.insert(userIndex)
            let user = users[userIndex]
            
            // Create the post
            var post: IGPost
            if i == 0 || i == 3 || i == 6 || i == 9 || i == 13 {
                // Carousels at positions 0, 3, 6, 9, 13 (5 total)
                if carouselIndex < carouselBundles.count {
                    let carousel = carouselBundles[carouselIndex]
                    post = createPost(user: user, carouselImages: carousel, caption: feedCaptions[i % feedCaptions.count])
                    
                    // Add UAS attribution (ensure first post always has tags)
                    let attribution = (i == 0) ? generateTaggedAccountsForFirstPost() : generateTaggedAccounts(seed: i, percentage: 50)
                    post = IGPost(
                        user: post.user,
                        coCreator: post.coCreator,
                        image: post.image,
                        videoName: post.videoName,
                        carouselImages: post.carouselImages,
                        caption: post.caption,
                        likes: post.likes,
                        likedBy: post.likedBy,
                        comments: post.comments,
                        shares: post.shares,
                        facePileAvatars: post.facePileAvatars,
                        audioName: post.audioName,
                        audioArtist: post.audioArtist,
                        albumArt: post.albumArt,
                        contextualSubstrings: post.contextualSubstrings,
                        isSuggested: post.isSuggested,
                        isSponsored: post.isSponsored,
                        ctaText: post.ctaText,
                        uasAttribution: attribution
                    )
                    
                    carouselIndex += 1
                    posts.append(post)
                }
                continue
            } else if i == 1 {
                // Second post: Specific photo with music and location substrings
                post = createPost(user: user, image: "IGC_Austin23_LockhartCityPark_SkatePark_001714.jpg", caption: feedCaptions[i % feedCaptions.count])
                
                // Add music and location substrings (music first)
                var secondPostSubstrings: [ContextualSubstring] = []
                secondPostSubstrings.append(ContextualSubstring(
                    type: .music,
                    text: "The Strokes · You Only Live Once",
                    icon: "music-pano"
                ))
                secondPostSubstrings.append(ContextualSubstring(
                    type: .location,
                    text: "Brooklyn, New York",
                    icon: nil  // Locations don't have glyphs
                ))
                
                post = IGPost(
                    user: post.user,
                    coCreator: post.coCreator,
                    image: post.image,
                    videoName: post.videoName,
                    carouselImages: post.carouselImages,
                    caption: post.caption,
                    likes: post.likes,
                    likedBy: post.likedBy,
                    comments: post.comments,
                    shares: post.shares,
                    facePileAvatars: post.facePileAvatars,
                    audioName: "You Only Live Once",
                    audioArtist: "The Strokes",
                    albumArt: nil,
                    contextualSubstrings: secondPostSubstrings,
                    isSuggested: false,
                    isSponsored: false,
                    ctaText: nil,
                    uasAttribution: generateTaggedAccounts(seed: i, percentage: 50)
                )
            } else if i == 2 || i == 5 || i == 8 || i == 10 || i >= 12 {
                // Videos at positions 2, 5, 8, 10, 12, 14-21 (12 total)
                if videoIndex < feedVideoNames.count {
                    let videoName = feedVideoNames[videoIndex]
                    post = createPost(user: user, videoName: videoName, caption: feedCaptions[i % feedCaptions.count])
                    videoIndex += 1
                } else {
                    continue
                }
            } else {
                // Photos at remaining positions (4, 7, 11, 16)
                let photoName = feedPhotoNames[photoIndex % feedPhotoNames.count]
                post = createPost(user: user, image: photoName, caption: feedCaptions[i % feedCaptions.count])
                photoIndex += 1
            }
            
            // Add contextual substrings based on media type
            var substrings: [ContextualSubstring] = []
            var isSuggested = false
            
            if post.videoName != nil {
                // Special case: jeans.mp4 is a paid partnership ad with Levi's
                let isJeansAd = post.videoName == "jeans.mp4"
                var coCreator: IGUser? = nil
                var isSponsored = false
                
                if isJeansAd {
                    // Create Levi's brand account as co-creator
                    coCreator = IGUser(
                        username: "levis",
                        avatarImage: "avatar_10.png",  // Use a distinct avatar
                        isVerified: true,
                        hasStory: false
                    )
                    
                    // Paid partnership substring only (no music)
                    substrings.append(ContextualSubstring(
                        type: .paidPartnership,
                        text: "Paid partnership",
                        icon: nil
                    ))
                    isSponsored = true
                } else {
                    // Regular videos: 100% get music attribution
                    let song = reelsSongs[videoIndex % reelsSongs.count]
                    substrings.append(ContextualSubstring(
                        type: .music,
                        text: "\(song.artist) · \(song.name)",
                        icon: "music-pano"
                    ))
                    
                    // Videos: 80% are suggested
                    if Double.random(in: 0...1) < 0.8 {
                        isSuggested = true
                        substrings.append(ContextualSubstring(
                            type: .suggested,
                            text: "Suggested for you",
                            icon: nil
                        ))
                    }
                    
                    // Videos: Some get "Made with Edits" (10%)
                    if Double.random(in: 0...1) < 0.1 {
                        substrings.append(ContextualSubstring(
                            type: .madeWithEdits,
                            text: "Made with Edits",
                            icon: nil
                        ))
                    }
                }
                
                // Videos: Make user verified
                let verifiedUser = IGUser(
                    username: post.user.username,
                    avatarImage: post.user.avatarImage,
                    isVerified: true,
                    hasStory: post.user.hasStory
                )
                
                // Assign audio metadata (none for sponsored posts)
                let song = isJeansAd ? nil : reelsSongs[videoIndex % reelsSongs.count]
                post = IGPost(
                    user: verifiedUser,
                    coCreator: coCreator,
                    image: post.image,
                    videoName: post.videoName,
                    carouselImages: post.carouselImages,
                    caption: post.caption,
                    likes: post.likes,
                    likedBy: post.likedBy,
                    comments: post.comments,
                    shares: post.shares,
                    facePileAvatars: post.facePileAvatars,
                    audioName: song?.name,
                    audioArtist: song?.artist,
                    albumArt: song?.albumArt,
                    contextualSubstrings: substrings,
                    isSuggested: isSuggested,
                    isSponsored: isSponsored,
                    ctaText: nil,
                    uasAttribution: generateTaggedAccounts(seed: i, percentage: 50)  // Videos: 50% have account tags
                )
            } else {
                // Photos/Carousels: Mix of locations and partnerships
                let hasContextual = Double.random(in: 0...1) < 0.6  // 60% get contextual
                
                if hasContextual {
                    let contextType = Double.random(in: 0...1)
                    if contextType < 0.7 {
                        // 70% locations
                        let location = locations[i % locations.count]
                        substrings.append(ContextualSubstring(
                            type: .location,
                            text: location,
                            icon: nil  // No icon for locations
                        ))
                    } else {
                        // 30% partnerships
                        let partner = partnershipAccounts[i % partnershipAccounts.count]
                        substrings.append(ContextualSubstring(
                            type: .partnership,
                            text: "In partnership with \(partner)",
                            icon: nil
                        ))
                    }
                }
                
                // Make the 4th post (index 4) suggested for testing Follow button on light background
                if i == 4 {
                    isSuggested = true
                    substrings.append(ContextualSubstring(
                        type: .suggested,
                        text: "Suggested for you",
                        icon: nil
                    ))
                }
                
                post = IGPost(
                    user: post.user,
                    coCreator: nil,
                    image: post.image,
                    videoName: post.videoName,
                    carouselImages: post.carouselImages,
                    caption: post.caption,
                    likes: post.likes,
                    likedBy: post.likedBy,
                    comments: post.comments,
                    shares: post.shares,
                    facePileAvatars: post.facePileAvatars,
                    audioName: post.audioName,
                    audioArtist: post.audioArtist,
                    albumArt: post.albumArt,
                    contextualSubstrings: substrings,
                    isSuggested: isSuggested,
                    isSponsored: false,
                    ctaText: nil,
                    uasAttribution: generateTaggedAccounts(seed: i, percentage: 50)  // Photos: 50% have account tags
                )
            }
            
            posts.append(post)
        }
        return posts
    }()
    
    // Realistic captions for reels
    private static let reelsCaptions = [
        "wait for it... 😂",
        "This trend is everything 🔥",
        "POV: living your best life",
        "No one asked but here we are 💀",
        "The vibes are immaculate ✨",
        "Tell me why this is so accurate",
        "Main character energy 🎬",
        "Just gonna leave this here",
        "This sound >>>>> 🎵",
        "When you know, you know",
        "It's the _____ for me",
        "Things just got interesting 👀",
        "Not me doing this at 3am",
        "The way I RAN to try this",
        "Period. 💅"
    ]
    
    // Reels (videos from Resources/Videos)
    // Skip index 0 (alex_anyways) for reels
    static let reelPosts: [IGPost] = {
        var posts: [IGPost] = []
        // Get all non-self users (exclude index 0)
        let allUserIndices = users.indices.filter { $0 != 0 }
        // Users with stories (for better distribution)
        let storyUserIndices = users.enumerated().compactMap { $0.element.hasStory && $0.offset != 0 ? $0.offset : nil }
        // 90% of reels should have verified users
        let verifiedUserIndices = users.enumerated().compactMap { $0.element.isVerified ? $0.offset : nil }.filter { $0 != 0 }
        
        for (index, videoName) in reelVideoNames.enumerated() {
            // Cycle through all users to ensure variety and ~50% with stories
            let userIndex: Int
            if index < allUserIndices.count {
                // First pass: use all users sequentially for variety
                userIndex = allUserIndices[index]
            } else {
                // After first pass: cycle through again
                userIndex = allUserIndices[index % allUserIndices.count]
            }
            let user = users[userIndex]
            
            // Random liked by users (2-3 random users)
            let likedByCount = Int.random(in: 2...3)
            var likedBy: [String] = []
            var usedIndices = Set<Int>()
            while likedBy.count < likedByCount {
                let randomIndex = Int.random(in: 1..<users.count)
                if !usedIndices.contains(randomIndex) && randomIndex != userIndex {
                    likedBy.append(users[randomIndex].username)
                    usedIndices.insert(randomIndex)
                }
            }
            
            // Facepile avatars (1-3 random avatars)
            let facePileCount = Int.random(in: 1...3)
            var facePileAvatars: [String] = []
            var facePileIndices = Set<Int>()
            while facePileAvatars.count < facePileCount {
                let randomIndex = Int.random(in: 0..<avatarNames.count)
                if !facePileIndices.contains(randomIndex) {
                    facePileAvatars.append(avatarNames[randomIndex])
                    facePileIndices.insert(randomIndex)
                }
            }
            
            // Get song info for this reel
            let song = reelsSongs[index % reelsSongs.count]
            
            posts.append(IGPost(
                user: user,
                coCreator: nil,
                image: nil,
                videoName: videoName,
                carouselImages: nil,
                caption: reelsCaptions[index % reelsCaptions.count],
                likes: Int.random(in: 3521...94837),
                likedBy: likedBy,
                comments: Int.random(in: 45...1823),
                shares: Int.random(in: 12...487),
                facePileAvatars: facePileAvatars,
                audioName: song.name,
                audioArtist: song.artist,
                albumArt: song.albumArt,
                contextualSubstrings: [],  // Reels tab doesn't show contextual substrings
                isSuggested: false,  // Not used in Reels tab
                isSponsored: false,
                ctaText: nil,
                uasAttribution: nil  // Reels tab doesn't show UAS tags
            ))
        }
        return posts
    }()
    
    // Explore posts (videos from Resources/Videos)
    // Skip index 0 (alex_anyways) for explore
    static let explorePosts: [IGPost] = {
        var posts: [IGPost] = []
        let exploreCaptions = reelsCaptions + feedCaptions  // Mix of both
        
        for (index, videoName) in exploreVideoNames.enumerated() {
            let userIndex = (index + 1) % users.count  // Start from user 1, skip alex_anyways
            let user = users[userIndex == 0 ? 1 : userIndex]  // Never use index 0
            
            // Random liked by users (2-3 random users)
            let likedByCount = Int.random(in: 2...3)
            var likedBy: [String] = []
            var usedIndices = Set<Int>()
            while likedBy.count < likedByCount {
                let randomIndex = Int.random(in: 1..<users.count)
                if !usedIndices.contains(randomIndex) && randomIndex != userIndex {
                    likedBy.append(users[randomIndex].username)
                    usedIndices.insert(randomIndex)
                }
            }
            
            // Facepile avatars (1-3 random avatars)
            let facePileCount = Int.random(in: 1...3)
            var facePileAvatars: [String] = []
            var facePileIndices = Set<Int>()
            while facePileAvatars.count < facePileCount {
                let randomIndex = Int.random(in: 0..<avatarNames.count)
                if !facePileIndices.contains(randomIndex) {
                    facePileAvatars.append(avatarNames[randomIndex])
                    facePileIndices.insert(randomIndex)
                }
            }
            
            posts.append(IGPost(
                user: user,
                coCreator: nil,
                image: nil,
                videoName: videoName,
                carouselImages: nil,
                caption: exploreCaptions[index % exploreCaptions.count],
                likes: Int.random(in: 1247...67891),
                likedBy: likedBy,
                comments: Int.random(in: 34...1234),
                shares: Int.random(in: 8...289),
                facePileAvatars: facePileAvatars,
                audioName: nil,
                audioArtist: nil,
                albumArt: nil,
                contextualSubstrings: [],  // Explore doesn't show contextual substrings
                isSuggested: false,  // Not used in Explore
                isSponsored: false,
                ctaText: nil,
                uasAttribution: nil  // Explore doesn't show UAS tags
            ))
        }
        return posts
    }()
    
    // Profile posts (self-profile images)
    static let profilePosts: [IGPost] = {
        var posts: [IGPost] = []
        let profileCaptions = [
            "Throwback to this day 💭",
            "Current mood",
            "Making it happen ⚡️",
            "Weekend well spent",
            "New chapter begins",
            "Life lately 📸",
            "Grateful for this view",
            "Taking it all in",
            "Good times & tan lines ☀️",
            "Living in the moment",
            "These are the days",
            "Captured this feeling"
        ]
        
        for (index, imageName) in selfProfileImages.enumerated() {
            // Random liked by users (2-3 random users)
            let likedByCount = Int.random(in: 2...3)
            var likedBy: [String] = []
            var usedIndices = Set<Int>()
            while likedBy.count < likedByCount {
                let randomIndex = Int.random(in: 1..<users.count)
                if !usedIndices.contains(randomIndex) {
                    likedBy.append(users[randomIndex].username)
                    usedIndices.insert(randomIndex)
                }
            }
            
            // Facepile avatars (1-3 random avatars)
            let facePileCount = Int.random(in: 1...3)
            var facePileAvatars: [String] = []
            var facePileIndices = Set<Int>()
            while facePileAvatars.count < facePileCount {
                let randomIndex = Int.random(in: 0..<avatarNames.count)
                if !facePileIndices.contains(randomIndex) {
                    facePileAvatars.append(avatarNames[randomIndex])
                    facePileIndices.insert(randomIndex)
                }
            }
            
            posts.append(IGPost(
                user: users[0],
                coCreator: nil,
                image: imageName,
                videoName: nil,
                carouselImages: nil,
                caption: profileCaptions[index % profileCaptions.count],
                likes: Int.random(in: 1834...12456),
                likedBy: likedBy,
                comments: Int.random(in: 23...567),
                shares: Int.random(in: 5...123),
                facePileAvatars: facePileAvatars,
                audioName: nil,
                audioArtist: nil,
                albumArt: nil,
                contextualSubstrings: [],  // Profile doesn't show contextual substrings
                isSuggested: false,  // Not used in Profile
                isSponsored: false,
                ctaText: nil,
                uasAttribution: nil  // Profile doesn't show UAS tags
            ))
        }
        return posts
    }()
    
    // Legacy posts (points to feedPosts)
    static var posts: [IGPost] { feedPosts }
    
    // MARK: - Helpers
    static func randomAvatar() -> String {
        return avatarNames.randomElement() ?? "avatar_1.png"
    }
    
    // Suggested users for In-Feed Unit (non-self users without stories)
    static var suggestedUsers: [IGUser] {
        return Array(users.filter { !$0.hasStory && $0.username != "alex_anyways" }.prefix(6))
    }
    
    // Reels for In-Feed Unit (use explore videos - same as explore grid)
    // Cached to prevent re-shuffling on every render
    static let suggestedReels: [IGPost] = {
        // Shuffle once and pick 6 reels
        return Array(explorePosts.shuffled().prefix(6))
    }()
}
