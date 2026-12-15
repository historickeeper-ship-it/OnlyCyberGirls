module OnlyCyberSkanks.Data

public class PhotoModeShot {
    public let screenshotIndex: Int32;
    public let pathHash: Uint32;
    public let path: String;
    public let creationDate: Uint64;
    public let displayTitle: String;
    public let caption: String;
    public let vibeIndex: Int32;
    public let isNSFW: Bool;
    public let brightnessLevel: Int32;
    public let basePayout: Int32;
    public let info: GameScreenshotInfo;

    public static func FromScreenshotInfo(info: GameScreenshotInfo, index: Int32) -> ref<PhotoModeShot> {
        let shot = new PhotoModeShot();
        info.screenshotIndex = index;
        shot.screenshotIndex = index;
        shot.pathHash = info.pathHash;
        shot.path = info.path;
        shot.creationDate = info.creationDate;
        shot.displayTitle = CommentPool.FormatPhotoTitle(info.path, index);
        shot.isNSFW = false;
        shot.caption = CommentPool.GetVibeCaptionForFeed(0, false, index);
        shot.vibeIndex = 0;
        shot.brightnessLevel = 0;
        shot.basePayout = 400;
        shot.info = info;
        return shot;
    }
}

public struct PostComment {
    public let author: String;
    public let body: String;
    public let tipAmount: Int32;
}

public struct UploadedPost {
    public let id: Int32;
    public let photoTitle: String;
    public let caption: String;
    public let likes: Int32;
    public let earnings: Int32;
    public let comments: array<PostComment>;
    public let screenshotPathHash: Uint32;
    public let isRealPhoto: Bool;
    public let isNSFW: Bool;
}

public struct WhaleSpicyRequest {
    public let requestId: Int32;
    public let whaleHandle: String;
    public let requiredVibeIndex: Int32;
    public let bonusEddies: Int32;
    public let dmPrompt: String;
    public let shoutoutComment: String;
}

public class CommentPool {
    public static func FormatPhotoTitle(path: String, index: Int32) -> String {
        if StrLen(path) == 0 {
            return s"Photo Mode Capture #\(index + 1)";
        }

        let name = path;
        let lastSlash = StrFindLast(name, "\\");
        let lastFwdSlash = StrFindLast(name, "/");
        if lastFwdSlash > lastSlash {
            lastSlash = lastFwdSlash;
        }
        if lastSlash >= 0 && lastSlash + 1 < StrLen(name) {
            name = StrMid(name, lastSlash + 1, StrLen(name) - (lastSlash + 1));
        }

        let dotIdx = StrFindLast(name, ".");
        if dotIdx > 0 {
            name = StrMid(name, 0, dotIdx);
        }

        if StrLen(name) == 0 {
            return s"Photo Mode Capture #\(index + 1)";
        }
        return name;
    }

    public static func GeneratePhotoCaption(seed: Int32) -> String {
        let captions: array<String> = [
            "Fresh off the Kiroshis. Night City never sleeps.",
            "Late night chrome check — subs get the full res.",
            "Caught the neon just right on this one.",
            "No filters, just Night City after dark.",
            "Exclusive drop straight from my camera roll.",
            "Tip jar's open, chooms. More sets coming soon.",
            "Zero corp censorship on this feed.",
            "New optics, new angle. Worth the sub?",
            "Caught this between gigs. Stay preem.",
            "Straight from Photo Mode to your neural link.",
            "Rain on the glass, neon on the chrome.",
            "You won't find this set on any public Net feed.",
            "Fresh out of Watson — who's still awake?",
            "Just a little preview before tonight's main drop.",
            "Better than any black-market BD on Jig-Jig Street.",
            "Felt cute, might flatline a scav later.",
            "High voltage lighting, high tier content.",
            "For my VIP subs who never miss a drop.",
            "Midnight skyline and fresh chrome polish.",
            "Your favorite Night City problem, live in 4K.",
            "Don't tell the fixers what I'm doing off the clock.",
            "No NetWatch, no limits, just pure neon.",
            "Drop a tip if you want the full private set.",
            "Stepped off the rooftop just to shoot this for you.",
            "Street cred pays the bills, subs pay for the chrome.",
            "Too hot for N54 News, just right for Only CyberSkanks.",
            "Quick mirror check before heading downtown.",
            "Every eddie goes straight into shinier implants.",
            "Keeping the city's optics glued to my feed.",
            "One shot, zero edits — pure Night City heat."
        ];

        let count = ArraySize(captions);
        let idx = RandRange(0, count);
        if idx < 0 || idx >= count {
            idx = Abs(seed) % count;
        }
        return captions[idx];
    }

    public static func GetVibeCount() -> Int32 {
        return 5;
    }

    public static func GetVibeName(vibeIndex: Int32) -> String {
        return CommentPool.GetVibeNameForFeed(vibeIndex, true);
    }

    public static func GetVibeNameForFeed(vibeIndex: Int32, isSpicy: Bool) -> String {
        if !isSpicy {
            switch vibeIndex {
                case 1: return "Kitsch Runway";
                case 2: return "Neokitsch Luxe";
                case 3: return "Afterlife Streetwear";
                case 4: return "Cyber-Avant-Garde";
                default: return "Street Editorial";
            }
        }
        switch vibeIndex {
            case 1: return "Jig-Jig Tease";
            case 2: return "Corpo Chic";
            case 3: return "Afterlife VIP";
            case 4: return "Netrunner Glow";
            default: return "Auto";
        }
    }

    public static func GetVibeCaption(vibeIndex: Int32, seed: Int32) -> String {
        return CommentPool.GetVibeCaptionForFeed(vibeIndex, false, seed);
    }

    public static func GetVibeCaptionForFeed(vibeIndex: Int32, isNSFW: Bool, seed: Int32) -> String {
        let pool: array<String>;
        if isNSFW {
            switch vibeIndex {
                case 1:
                    pool = [
                        "Uncensored Jig-Jig after hours — PPV vault only, no free previews.",
                        "Pink neon on bare chrome. Unlock the full spicy set right here.",
                        "Way too explicit for the public feed — Jig-Jig VIPs eat first.",
                        "Clothes off, neon up. Tip heavy if you want the encore cut.",
                        "Hotter than a black-market Jig-Jig BD scroll — full private set live.",
                        "Midnight tease turned all the way up. Vault members get every angle."
                    ];
                    break;
                case 2:
                    pool = [
                        "Penthouse private set — corporate expense accounts welcome.",
                        "Silk dropped on the suite floor. Executive whales to the front.",
                        "Konpeki after-dark exclusive. High rollers only behind this paywall.",
                        "Champagne, bare skin, and zero NetWatch filters — worth every eddie.",
                        "Charter Hill private vault drop. Show me that quarterly bonus.",
                        "No boardroom dress code here — unlock the full VIP penthouse set."
                    ];
                    break;
                case 3:
                    pool = [
                        "Unzipped the merc gear after a clean gig — Afterlife VIPs get first look.",
                        "No armor, all heat. Tip like you just pulled off a major-league heist.",
                        "Between contracts and wearing almost nothing. Full set in the Vault.",
                        "Afterlife regulars asked for something spicier — consider it delivered.",
                        "Off the clock, out of uniform. Exclusive SPICY drop for my heavy tippers.",
                        "Dangerous in the street, even worse behind the paywall."
                    ];
                    break;
                case 4:
                    pool = [
                        "Direct neural overheat — uncensored 4K set straight from the chair.",
                        "Stripped the ICE and everything else. Jack in and tip to keep it live.",
                        "Overclocked, underdressed, and strictly behind the SPICY paywall.",
                        "Zero firewalls, zero clothes — full spicy Netrunner set unlocked.",
                        "Breaching your Kiroshis with the uncropped private vault cut.",
                        "High voltage skin & cyan glow — no public Net feed can host this."
                    ];
                    break;
                default:
                    pool = [
                        "Uncensored Vault exclusive — too hot for the public FASHION feed.",
                        "Private PPV drop for my biggest tippers. Zero filters, full heat.",
                        "You asked for spicy, V delivered. Unlock the full set right here.",
                        "No N54 censors, no clothes, just Night City after dark.",
                        "Straight into the SPICY Vault — worth every single eddie.",
                        "Keeping the whales happy tonight. Drop a tip for the next angle.",
                        "Behind the paywall where the real eddies live.",
                        "Late-night private shoot — only my VIP vault gets to see this."
                    ];
                    break;
            }
        } else {
            switch vibeIndex {
                case 1:
                    pool = [
                        "Kitsch Runway lookbook — loud neon, chrome accents, and pure Westbrook heat.",
                        "Pink holograms and street couture on Jig-Jig. Style over substance, chooms!",
                        "Neon-drenched editorial straight from Japantown — share this fit with your crew!",
                        "Electric colors, glossy synth-leather, and midnight street-fashion energy.",
                        "Westbrook runway vibes after dark. Follow the feed for daily lookbooks!",
                        "Shot on location under the Westbrook signs — peak Night City Kitsch."
                    ];
                    break;
                case 2:
                    pool = [
                        "Neokitsch Luxe editorial — Jinguji tailoring meets Charter Hill skyline.",
                        "High-fashion chrome and penthouse silhouettes above the smog line.",
                        "Dressed straight out of Avante in Corpo Plaza. Sub for more luxe shoots!",
                        "Gold-plated optics and couture lines — Night City luxury at its finest.",
                        "Konpeki-grade fashion shoot. Clean lighting, sharp fit, zero compromises.",
                        "Executive Neokitsch lookbook live — follow the climb to Night City #1!"
                    ];
                    break;
                case 3:
                    pool = [
                        "Afterlife Streetwear shoot — tactical layers, matte chrome, and killer angles.",
                        "Merc couture between contracts. Who says armored weave can't be high fashion?",
                        "Watson urban editorial — fresh jacket, custom iron, and midnight concrete.",
                        "Major-league street style straight off the Afterlife steps. Hit subscribe!",
                        "Hard-edged Night City streetwear lookbook — built for the streets, shot in 4K.",
                        "Tactical chic with a rebel edge. Share this fit with every merc on the Net!"
                    ];
                    break;
                case 4:
                    pool = [
                        "Cyber-Avant-Garde studio shoot — glowing circuitry and sculpted chrome.",
                        "Holographic fabrics and cyan rim-lighting straight out of a Netrunner lookbook.",
                        "High-tech couture meets deep-Net aesthetic. Follow for daily 4K editorials!",
                        "Overclocked fashion — sleek synth-weave, neon accents, and razor-sharp optics.",
                        "Future-forward Night City runway look. Broadcasting live in crisp 4K!",
                        "Zero-latency style — dark-glass reflections and pure cybernetic elegance."
                    ];
                    break;
                default:
                    pool = [
                        "Night City street-fashion editorial — fresh off the Kiroshis in 4K.",
                        "Golden-hour skyline and a brand-new fit. Follow for daily fashion drops!",
                        "No studio needed when the whole city is your runway.",
                        "Caught the rain-slick neon just right for tonight's lookbook shoot.",
                        "Fresh outfit check straight out of Watson — worth the follow?",
                        "Mixing street chrome with high-fashion lines. New lookbooks every day!",
                        "Midnight crosswalks, sharp tailoring, and pure Night City atmosphere.",
                        "Editorial shot between gigs — keeping the city's optics glued to my feed."
                    ];
                    break;
            }
        }

        let count = ArraySize(pool);
        let idx = RandRange(0, count);
        if idx < 0 || idx >= count {
            idx = Abs(seed) % count;
        }
        return pool[idx];
    }

    public static func GetWhaleSpicyRequest(requestId: Int32, rankTier: Int32) -> WhaleSpicyRequest {
        let req: WhaleSpicyRequest;
        let slot = ((requestId - 1) % 6) + 1;
        let rankBonus = Max(0, rankTier - 1) * 75;
        req.requestId = requestId;
        switch slot {
            case 1:
                req.whaleHandle = "ArasakaExec_VIP";
                req.requiredVibeIndex = 2;
                req.bonusEddies = 550 + rankBonus;
                req.dmPrompt = "Drop something hot in the SPICY Vault with a [Corpo Chic] vibe — I'll wire a fat bonus.";
                req.shoutoutComment = "WHALE REQUEST FULFILLED! Worth every eddie — transferring your executive bonus now, V.";
                break;
            case 2:
                req.whaleHandle = "CharterHillSugar";
                req.requiredVibeIndex = 1;
                req.bonusEddies = 500 + rankBonus;
                req.dmPrompt = "Craving an uncensored [Jig-Jig Tease] SPICY drop tonight. Deliver it and I'll tip huge!";
                req.shoutoutComment = "OH YES! Pure Jig-Jig fire in the Vault — biggest tip of the night just landed!";
                break;
            case 3:
                req.whaleHandle = "MilitechWhale";
                req.requiredVibeIndex = 3;
                req.bonusEddies = 600 + rankBonus;
                req.dmPrompt = "Give me a SPICY [Afterlife VIP] set — eddies are loaded and ready to transfer.";
                req.shoutoutComment = "EXACTLY what I paid for. Best spicy creator in Night City — bonus wired!";
                break;
            case 4:
                req.whaleHandle = "KiroshiBoardVIP";
                req.requiredVibeIndex = 4;
                req.bonusEddies = 575 + rankBonus;
                req.dmPrompt = "Looking for a private SPICY [Netrunner Glow] drop. Post it to the Vault for a VIP payout!";
                req.shoutoutComment = "Overclocked my optics with that Vault drop! Private whale bonus sent!";
                break;
            case 5:
                req.whaleHandle = "KonpekiSuite99";
                req.requiredVibeIndex = 2;
                req.bonusEddies = 650 + rankBonus;
                req.dmPrompt = "My penthouse crew wants a SPICY [Corpo Chic] exclusive — name your price, V.";
                req.shoutoutComment = "Konpeki-grade perfection! Tipped double for fulfilling my SPICY request!";
                break;
            default:
                req.whaleHandle = "CrystalPalaceGuest";
                req.requiredVibeIndex = 1;
                req.bonusEddies = 700 + rankBonus;
                req.dmPrompt = "Bored in orbit — drop a SPICY [Jig-Jig Tease] shot in the Vault for a massive tip!";
                req.shoutoutComment = "Best view from orbit! Wired a massive Crystal Palace whale bonus to your jar!";
                break;
        }
        return req;
    }

    public static func GetCreatorReplies() -> array<String> {
        let replies: array<String> = [
            "Thanks for the eddies, chooms! More drops coming tonight.",
            "Appreciate the love — check CONTACT if you're looking for a VIP meet.",
            "Stay subbed, the next set is going to break your Kiroshis.",
            "Tippers always get priority in my DMs. Stay preem!",
            "Night City's best fans right here — keep climbing with me to #1!",
            "New chrome, new angles, zero limits. Thanks for the support!"
        ];
        return replies;
    }

    public static func GenerateComments(count: Int32, streetCred: Int32) -> array<PostComment> {
        return CommentPool.GenerateCommentsForRank(count, streetCred, 1, 0);
    }

    public static func GenerateCommentsForRank(
        count: Int32,
        streetCred: Int32,
        rankTier: Int32,
        tipChanceBonus: Int32
    ) -> array<PostComment> {
        return CommentPool.GenerateCommentsWithPromo(count, streetCred, rankTier, tipChanceBonus, false);
    }

    public static func GenerateCommentsWithPromo(
        count: Int32,
        streetCred: Int32,
        rankTier: Int32,
        tipChanceBonus: Int32,
        guaranteeWhale: Bool
    ) -> array<PostComment> {
        return CommentPool.GenerateCommentsWithVibe(count, streetCred, rankTier, tipChanceBonus, guaranteeWhale, 0);
    }

    public static func GenerateCommentsWithVibe(
        count: Int32,
        streetCred: Int32,
        rankTier: Int32,
        tipChanceBonus: Int32,
        guaranteeWhale: Bool,
        vibeIndex: Int32
    ) -> array<PostComment> {
        return CommentPool.GenerateCommentsForFeed(count, streetCred, rankTier, tipChanceBonus, guaranteeWhale, vibeIndex, false);
    }

    public static func GenerateCommentsForFeed(
        count: Int32,
        streetCred: Int32,
        rankTier: Int32,
        tipChanceBonus: Int32,
        guaranteeWhale: Bool,
        vibeIndex: Int32,
        isNSFW: Bool
    ) -> array<PostComment> {
        let authors: array<String> = [
            "Choomba_99",
            "KiroshiSimp",
            "NeonGonk",
            "WatsonWhale",
            "CorpoBurner42",
            "MaelstromMike",
            "JigJigRegular",
            "PreemPixel",
            "NetRunnerX",
            "AldecaldoDrifter",
            "KabukiKid77",
            "HeywoodHeat",
            "ChromeChaser",
            "BraindanceJunkie",
            "RipperDocRick",
            "PacificaGhost",
            "NorthsideNiko",
            "SantoDomingoSam",
            "MetroLineVIP",
            "CyberOpticFan",
            "KerryFanboy",
            "NightCorpIntern",
            "GlenCruiser",
            "BadlandsBiker",
            "DelamainRider",
            "N54Watcher",
            "CloudsDreamer",
            "MoxSupporter"
        ];

        let bodies: array<String>;
        if isNSFW {
            bodies = [
                "Damn V, you're gonna fry my neural link posting shots like this.",
                "Instant unlock — worth every single eddie and then some.",
                "My Kiroshis just overheated zooming in on this set.",
                "Forget Lizzie's BDs, nothing in Night City turns me on like your Vault.",
                "Bare skin, neon glow, zero chill — take my eddies right now.",
                "Just locked my apartment door and tipped double. Drop another one tonight!",
                "Zeroed my bank account for this Vault drop and I'd do it again.",
                "My ripperdoc warned me about my heart rate — worth the risk, V.",
                "That curve and that lighting should be flat-out illegal under NCPD law.",
                "I've been staring at this shot for ten minutes straight. Pure sin.",
                "Every gig payout I make ends up in your SPICY Vault.",
                "Filthiest, hottest feed on the entire Net — nobody even comes close.",
                "Just tipped extra — please tell me there's an even naughtier angle coming!",
                "No black-market scroll on Jig-Jig Street hits half as hard as this.",
                "Worth skipping rent in Megabuilding H10 just to see you undress.",
                "Saved straight to my private encrypted shard. Don't ever stop, V.",
                "Tell me you're taking private bookings — I'd pay triple just to touch.",
                "Unlocked the SPICY Vault in 0.1 seconds — holy hell, V!",
                "You know exactly what you're doing to us behind that paywall.",
                "Finally went full SPICY — worth every eddie of the VIP tier and more!",
                "If my output catches me looking at this, I'm blaming you, V.",
                "Pure after-dark temptation. Take all my eddies already!"
            ];
        } else {
            bodies = [
                "That outfit is straight fire — where'd you score that jacket?!",
                "Nova lighting on this shoot, pure magazine-cover quality!",
                "Cleanest fashion aesthetic in Night City, instant sub!",
                "Just shared your FASHION feed to my whole crew — everyone's following!",
                "That chrome-to-fabric contrast is seriously next level.",
                "Jinguji should be paying YOU to model their next line.",
                "The framing and neon reflections on this shot are pure art, choom.",
                "Best street-fashion lookbook on the entire Net right now!",
                "Need a full 4K editorial set in this exact outfit!",
                "Color palette on this shoot is immaculate — instant follow.",
                "You make Night City look like a high-fashion runway.",
                "Saved this straight to my style inspiration shard!",
                "Preem streetwear! My whole squad is copying this fit tonight.",
                "Lighting, pose, chrome — 10/10 editorial shot.",
                "Trending across Watson right now, best style feed on Only CyberSkanks!",
                "Seriously, who's your stylist? Every drop looks like a cover shoot.",
                "Top-tier Night City photography right here. Keep the lookbooks coming!",
                "That silhouette against the neon skyline is unreal. Subbed!"
            ];
        }

        if rankTier >= 3 || vibeIndex == 3 {
            ArrayPush(authors, "AfterlifeMerc");
            ArrayPush(authors, "LizzieVIP_77");
            ArrayPush(authors, "JapantownFixer");
            ArrayPush(authors, "RogueFan_NC");
            if isNSFW {
                ArrayPush(bodies, "Half the Afterlife is hiding in the booths checking your SPICY Vault right now.");
                ArrayPush(bodies, "Name your price for a private night, V — merc eddies spend fast.");
                ArrayPush(bodies, "Just cleared a fixer contract and blew half the cut on your Vault.");
            } else {
                ArrayPush(bodies, "Tactical streetwear done right — whole Afterlife is following your lookbooks!");
                ArrayPush(bodies, "Armored weave never looked this good. Preem merc fashion, V!");
                ArrayPush(bodies, "Best urban streetwear shoot in Watson — instant follow from the Afterlife crew.");
            }
        }

        if vibeIndex == 1 {
            ArrayPush(authors, "JigJigVIP");
            ArrayPush(authors, "WestbrookOwl");
            if isNSFW {
                ArrayPush(bodies, "Pure Jig-Jig after-hours heat — way too wicked for the public feed!");
                ArrayPush(bodies, "Pink neon on bare skin... take my eddies and keep teasing us!");
            } else {
                ArrayPush(bodies, "Peak Kitsch Runway energy! Those Westbrook neon colors pop so hard!");
                ArrayPush(bodies, "Loud, bold, and 100% Japantown couture — love this fashion shoot!");
            }
        } else if vibeIndex == 2 {
            ArrayPush(authors, "CorpoPlazaExec");
            ArrayPush(authors, "SakaTowerSuit");
            if isNSFW {
                ArrayPush(bodies, "Penthouse temptation at its finest. Expect an obscene corporate tip.");
                ArrayPush(bodies, "Silk on the floor, chrome in the light — pure Corpo Plaza sin.");
            } else {
                ArrayPush(bodies, "Pure Neokitsch Luxe — looks straight out of an Avante flagship lookbook!");
                ArrayPush(bodies, "Jinguji tailoring and Charter Hill elegance. Best high-fashion feed in NC!");
            }
        } else if vibeIndex == 4 {
            ArrayPush(authors, "IceBreaker_77");
            ArrayPush(authors, "NetwatchDropout");
            if isNSFW {
                ArrayPush(bodies, "Zero ICE, zero clothes — you just melted my cyberdeck, V!");
                ArrayPush(bodies, "Overclocked my optics and my pulse. Best dirty Netrunner drop on the Net!");
            } else {
                ArrayPush(bodies, "That Cyber-Avant-Garde lighting and synth-weave styling is unreal!");
                ArrayPush(bodies, "Future-forward chrome couture — looks like a Kiroshi flagship ad shoot!");
            }
        }

        let whaleAuthors: array<String> = [
            "ArasakaExec_VIP",
            "CharterHillSugar",
            "KonpekiSuite99",
            "MilitechWhale",
            "OrbitalAirElite",
            "NorthOakPatron",
            "KangTaoDirector",
            "BiotechnicaVP",
            "KiroshiBoardVIP",
            "CrystalPalaceGuest"
        ];

        let whaleBodies: array<String> = isNSFW
            ? [
                "Now THAT is what I burn corporate eddies for. Keep the SPICY Vault filthy, V!",
                "Unlocked in a heartbeat — wiring an obscene executive tip straight to your jar.",
                "Best wicked drop in Night City. Name your price for a private penthouse night!",
                "Worth an entire quarterly bonus. Keep showing off like this and I'm yours.",
                "Locked my suite door and put this on my SmartFrame — massive whale tip incoming!",
                "You own every high roller on Only CyberSkanks. Take these eddies and keep teasing!"
            ]
            : [
                "Great fashion teaser, V — drop something in the SPICY Vault and I'll tip double!",
                "Love the look, now give us an uncensored SPICY set and watch my eddies fly.",
                "Clean shot! Post a SPICY Vault drop next and I'll empty my corporate account.",
                "Private meetup or SPICY Vault next? Eddies are no object.",
                "Top of my feed every night — waiting on that next spicy Vault exclusive!"
            ];

        let whaleVibeBonus = (vibeIndex == 2 ? 10 : 0) + (isNSFW ? 12 : 0);
        let vibeTipBonus = ((vibeIndex == 1 || vibeIndex == 3 || vibeIndex == 4) ? 5 : 0) + (isNSFW ? 10 : 0);

        let results: array<PostComment>;
        let i: Int32 = 0;
        while i < count {
            let forceWhale = guaranteeWhale && i == 0;
            let whaleChance = (rankTier >= 4 ? (15 + (rankTier - 3) * 12) : 0) + whaleVibeBonus;
            let isWhale = forceWhale || (whaleChance > 0 && RandRange(0, 100) < whaleChance);
            let comment: PostComment;

            if isWhale {
                let wAuthorIdx = RandRange(0, ArraySize(whaleAuthors));
                let wBodyIdx = RandRange(0, ArraySize(whaleBodies));
                comment.author = whaleAuthors[wAuthorIdx];
                comment.body = whaleBodies[wBodyIdx];
                comment.tipAmount = RandRange(180, 400) + (streetCred * 8) + (rankTier * 70);
            } else {
                let authorIdx = RandRange(0, ArraySize(authors));
                let bodyIdx = RandRange(0, ArraySize(bodies));
                let tipRoll = RandRange(0, 100);
                let tipThreshold = 55 - tipChanceBonus - vibeTipBonus;
                if tipThreshold < 15 {
                    tipThreshold = 15;
                }

                let tip: Int32 = 0;
                if tipRoll > tipThreshold {
                    tip = RandRange(25, 100) + (streetCred * 5) + ((rankTier - 1) * 20);
                }

                comment.author = authors[authorIdx];
                comment.body = bodies[bodyIdx];
                comment.tipAmount = tip;
            }

            ArrayPush(results, comment);
            i += 1;
        }

        return results;
    }
}
