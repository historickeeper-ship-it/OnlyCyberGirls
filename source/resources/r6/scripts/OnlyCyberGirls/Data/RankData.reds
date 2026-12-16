module OnlyCyberGirls.Data

public struct CreatorRankInfo {
    public let tier: Int32;
    public let title: String;
    public let badge: String;
    public let minSubscribers: Int32;
    public let minOriginals: Int32;
    public let payoutMultiplierPct: Int32;
    public let tipChanceBonus: Int32;
    public let milestoneReward: Int32;
    public let perkSummary: String;
}

public struct RivalCreator {
    public let handle: String;
    public let tagline: String;
    public let subscribers: Int32;
    public let dailyGrowthBase: Int32;
    public let maxSubscribers: Int32;
    public let defeatBonus: Int32;
    public let calloutComment: String;
}

public struct RivalCollabInfo {
    public let rivalIndex: Int32;
    public let handle: String;
    public let requiredVibeIndex: Int32;
    public let bonusEddies: Int32;
    public let bonusSubs: Int32;
    public let dmPrompt: String;
    public let shoutoutComment: String;
}

public struct LeaderboardEntry {
    public let position: Int32;
    public let handle: String;
    public let subscribers: Int32;
    public let recentDelta: Int32;
    public let isPlayer: Bool;
    public let badge: String;
    public let rankBadge: String;
}

public class CreatorProgression {
    public static func GetAllRanks() -> array<CreatorRankInfo> {
        let ranks: array<CreatorRankInfo>;

        let r1: CreatorRankInfo;
        r1.tier = 1;
        r1.title = "Street Amateur";
        r1.badge = "[AMATEUR]";
        r1.minSubscribers = 0;
        r1.minOriginals = 0;
        r1.payoutMultiplierPct = 100;
        r1.tipChanceBonus = 0;
        r1.milestoneReward = 0;
        r1.perkSummary = "Base payouts";
        ArrayPush(ranks, r1);

        let r2: CreatorRankInfo;
        r2.tier = 2;
        r2.title = "Kabuki Newcomer";
        r2.badge = "[NEWCOMER]";
        r2.minSubscribers = 150;
        r2.minOriginals = 3;
        r2.payoutMultiplierPct = 108;
        r2.tipChanceBonus = 3;
        r2.milestoneReward = 200;
        r2.perkSummary = "+8% payouts, +3% tip chance";
        ArrayPush(ranks, r2);

        let r3: CreatorRankInfo;
        r3.tier = 3;
        r3.title = "Jig-Jig Regular";
        r3.badge = "[REGULAR]";
        r3.minSubscribers = 400;
        r3.minOriginals = 6;
        r3.payoutMultiplierPct = 116;
        r3.tipChanceBonus = 6;
        r3.milestoneReward = 350;
        r3.perkSummary = "+16% payouts, +6% tip chance, Rich Fans";
        ArrayPush(ranks, r3);

        let r4: CreatorRankInfo;
        r4.tier = 4;
        r4.title = "Watson Rising";
        r4.badge = "[RISING]";
        r4.minSubscribers = 900;
        r4.minOriginals = 10;
        r4.payoutMultiplierPct = 125;
        r4.tipChanceBonus = 9;
        r4.milestoneReward = 550;
        r4.perkSummary = "+25% payouts, +9% tip chance, Corpo Fans";
        ArrayPush(ranks, r4);

        let r5: CreatorRankInfo;
        r5.tier = 5;
        r5.title = "Neon Heartbreaker";
        r5.badge = "[STAR]";
        r5.minSubscribers = 1800;
        r5.minOriginals = 15;
        r5.payoutMultiplierPct = 135;
        r5.tipChanceBonus = 12;
        r5.milestoneReward = 850;
        r5.perkSummary = "+35% payouts, +12% tip chance, Corpo VIPs";
        ArrayPush(ranks, r5);

        let r6: CreatorRankInfo;
        r6.tier = 6;
        r6.title = "Watson Verified";
        r6.badge = "[VERIFIED]";
        r6.minSubscribers = 3200;
        r6.minOriginals = 21;
        r6.payoutMultiplierPct = 146;
        r6.tipChanceBonus = 16;
        r6.milestoneReward = 1200;
        r6.perkSummary = "+46% payouts, +16% tip chance, Corpo Whales";
        ArrayPush(ranks, r6);

        let r7: CreatorRankInfo;
        r7.tier = 7;
        r7.title = "Afterlife Muse";
        r7.badge = "[MUSE]";
        r7.minSubscribers = 5200;
        r7.minOriginals = 28;
        r7.payoutMultiplierPct = 158;
        r7.tipChanceBonus = 20;
        r7.milestoneReward = 1650;
        r7.perkSummary = "+58% payouts, +20% tip chance, Afterlife High Rollers";
        ArrayPush(ranks, r7);

        let r8: CreatorRankInfo;
        r8.tier = 8;
        r8.title = "Corpo Fantasy";
        r8.badge = "[VIP]";
        r8.minSubscribers = 8000;
        r8.minOriginals = 36;
        r8.payoutMultiplierPct = 172;
        r8.tipChanceBonus = 24;
        r8.milestoneReward = 2200;
        r8.perkSummary = "+72% payouts, +24% tip chance, Night City Celebrities";
        ArrayPush(ranks, r8);

        let r9: CreatorRankInfo;
        r9.tier = 9;
        r9.title = "Night City Icon";
        r9.badge = "[ICON]";
        r9.minSubscribers = 12000;
        r9.minOriginals = 45;
        r9.payoutMultiplierPct = 186;
        r9.tipChanceBonus = 27;
        r9.milestoneReward = 2800;
        r9.perkSummary = "+86% payouts, +27% tip chance, Elite VIP Patrons";
        ArrayPush(ranks, r9);

        let r10: CreatorRankInfo;
        r10.tier = 10;
        r10.title = "Top 0.1% Legend";
        r10.badge = "[#1 LEGEND]";
        r10.minSubscribers = 18000;
        r10.minOriginals = 55;
        r10.payoutMultiplierPct = 200;
        r10.tipChanceBonus = 30;
        r10.milestoneReward = 4000;
        r10.perkSummary = "2x payouts, +30% tip chance, Night City #1 Icon";
        ArrayPush(ranks, r10);

        return ranks;
    }

    public static func GetRankByTier(tier: Int32) -> CreatorRankInfo {
        let ranks = CreatorProgression.GetAllRanks();
        for r in ranks {
            if r.tier == tier {
                return r;
            }
        }
        return ranks[0];
    }

    public static func ResolveRank(subscribers: Int32, originalUploads: Int32) -> CreatorRankInfo {
        let ranks = CreatorProgression.GetAllRanks();
        let current = ranks[0];
        for r in ranks {
            if subscribers >= r.minSubscribers && originalUploads >= r.minOriginals {
                current = r;
            }
        }
        return current;
    }

    public static func ResolveRankBySubsOnly(subscribers: Int32) -> CreatorRankInfo {
        return CreatorProgression.ResolveRank(subscribers, 999);
    }

    public static func HasNextRank(currentTier: Int32) -> Bool {
        let ranks = CreatorProgression.GetAllRanks();
        return currentTier < ArraySize(ranks);
    }

    public static func GetNextRank(currentTier: Int32) -> CreatorRankInfo {
        let ranks = CreatorProgression.GetAllRanks();
        let nextIdx = currentTier;
        if nextIdx >= ArraySize(ranks) {
            return ranks[ArraySize(ranks) - 1];
        }
        if nextIdx < 0 {
            return ranks[0];
        }
        return ranks[nextIdx];
    }

    private static func MakeRival(
        handle: String,
        tagline: String,
        startSubs: Int32,
        dailyGrowth: Int32,
        maxSubs: Int32,
        defeatBonus: Int32,
        callout: String
    ) -> RivalCreator {
        let rv: RivalCreator;
        rv.handle = handle;
        rv.tagline = tagline;
        rv.subscribers = startSubs;
        rv.dailyGrowthBase = dailyGrowth;
        rv.maxSubscribers = maxSubs;
        rv.defeatBonus = defeatBonus;
        rv.calloutComment = callout;
        return rv;
    }

    // 12 Night City rivals ordered by starting subscriber count.
    // Their live subscriber counts grow over in-game time so they climb ranks too.
    public static func GetRivalsAscending() -> array<RivalCreator> {
        let rivals: array<RivalCreator>;

        ArrayPush(rivals, CreatorProgression.MakeRival(
            "WatsonNewbie", "Kabuki Alley Rookie", 65, 8, 420, 150,
            "Whoa, you passed me already?! Guess I gotta step up my lighting."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "KabukiChrome", "Watson Street Hustler", 140, 14, 900, 250,
            "Okay choom, you just passed my sub count. Don't get comfortable."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "JigJigGlow", "Westbrook Night Owl", 280, 22, 1600, 400,
            "My Jig-Jig regulars are all talking about your feed now. Respect."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "NeonDoll99", "Japantown Fan Favorite", 520, 32, 2600, 600,
            "Half of Japantown just unsubbed from me for your page. Wild."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "GlenHeat_77", "Heywood Underground", 880, 45, 3800, 850,
            "Heywood's got a new favorite creator. Wait till my next drop though."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "MoxQueen_NC", "Lizzie's Bar Headliner", 1450, 65, 5200, 1200,
            "You actually beat my numbers?! Lizzie's is talking about nobody else tonight."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "AfterlifeVixen", "Mercs' Secret Crush", 2200, 85, 6800, 1600,
            "Even the Afterlife regulars are tipping you now. Preem hustle, V."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "PacificaVibe", "Coastview Wildcard", 3000, 110, 8500, 2000,
            "Zero corp backing and you still passed me. Respect from Pacifica."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "CloudsVIP_X", "Charter Hill Exclusive", 4100, 140, 10500, 2500,
            "Even my Charter Hill whales are tipping you now. See you at the top."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "CorpoVelvet", "Arasaka Tower Whisper", 5800, 180, 12800, 3200,
            "Corporate execs are cancelling my tier for yours. Impressive."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "KonpekiMuse", "North Oak Socialite", 7600, 220, 15000, 4000,
            "Only one spot left above you now, V. Don't blink."
        ));
        ArrayPush(rivals, CreatorProgression.MakeRival(
            "LizzyShadow", "Braindance Royalty", 9800, 260, 18500, 5000,
            "Crown's yours, V. Official #1 on Only CyberGirls — whole city wants a piece."
        ));

        return rivals;
    }

    public static func GetCollabForRival(rivalIndex: Int32, out collab: RivalCollabInfo) -> Bool {
        switch rivalIndex {
            case 2:
                collab.rivalIndex = 2;
                collab.handle = "JigJigGlow";
                collab.requiredVibeIndex = 1;
                collab.bonusEddies = 900;
                collab.bonusSubs = 110;
                collab.dmPrompt = "My regulars won't stop talking about you. Drop a Jig-Jig Tease shot and we'll split the hype!";
                collab.shoutoutComment = "COLLAB DROP LIVE! Everybody go tip V right now — pure Jig-Jig fire!";
                return true;
            case 5:
                collab.rivalIndex = 5;
                collab.handle = "MoxQueen_NC";
                collab.requiredVibeIndex = 1;
                collab.bonusEddies = 1500;
                collab.bonusSubs = 160;
                collab.dmPrompt = "Lizzie's crowd loves your feed. Upload a Jig-Jig Tease collab and I'll shout you out!";
                collab.shoutoutComment = "Official Lizzie's Bar collab with V! Whole Mox crew is subbing tonight.";
                return true;
            case 6:
                collab.rivalIndex = 6;
                collab.handle = "AfterlifeVixen";
                collab.requiredVibeIndex = 3;
                collab.bonusEddies = 2000;
                collab.bonusSubs = 210;
                collab.dmPrompt = "Afterlife mercs are obsessed with us. Post an Afterlife VIP shot for a massive collab drop!";
                collab.shoutoutComment = "Mercs' favorite duo just broke the feed. Drinks at the Afterlife are on us!";
                return true;
            case 9:
                collab.rivalIndex = 9;
                collab.handle = "CorpoVelvet";
                collab.requiredVibeIndex = 2;
                collab.bonusEddies = 2800;
                collab.bonusSubs = 280;
                collab.dmPrompt = "You stole my Arasaka whales. Drop a Corpo Chic set with me and watch the tips explode.";
                collab.shoutoutComment = "Executive-tier collab with V — Charter Hill whales just emptied their accounts!";
                return true;
            case 11:
                collab.rivalIndex = 11;
                collab.handle = "LizzyShadow";
                collab.requiredVibeIndex = 4;
                collab.bonusEddies = 4000;
                collab.bonusSubs = 400;
                collab.dmPrompt = "New #1 in Night City! Drop a Netrunner Glow finale collab so we break the whole Net.";
                collab.shoutoutComment = "HISTORIC #1 COLLAB! Night City's brightest star just took over Only CyberGirls!";
                return true;
            default:
                return false;
        }
    }

    public static func GetPlayerLeaderboardPosition(playerSubs: Int32, liveRivalSubs: array<Int32>) -> Int32 {
        let pos: Int32 = 1;
        for s in liveRivalSubs {
            if s > playerSubs {
                pos += 1;
            }
        }
        return pos;
    }

    // Builds the full sorted leaderboard (descending by subscribers) combining V and all live rivals.
    public static func BuildLiveLeaderboard(
        playerSubs: Int32,
        playerBadge: String,
        liveRivalSubs: array<Int32>,
        rivalDeltas: array<Int32>
    ) -> array<LeaderboardEntry> {
        let rivals = CreatorProgression.GetRivalsAscending();
        let entries: array<LeaderboardEntry>;

        // Add player entry
        let pe: LeaderboardEntry;
        pe.position = 0;
        pe.handle = "V (YOU)";
        pe.subscribers = playerSubs;
        pe.recentDelta = 0;
        pe.isPlayer = true;
        pe.badge = playerBadge;
        pe.rankBadge = playerBadge;
        ArrayPush(entries, pe);

        // Add live rival entries
        let count = ArraySize(rivals);
        let i: Int32 = 0;
        while i < count {
            let rv = rivals[i];
            let subs = (i < ArraySize(liveRivalSubs)) ? liveRivalSubs[i] : rv.subscribers;
            let delta = (i < ArraySize(rivalDeltas)) ? rivalDeltas[i] : 0;
            let rvRank = CreatorProgression.ResolveRankBySubsOnly(subs);

            let re: LeaderboardEntry;
            re.position = 0;
            re.handle = s"@\(rv.handle)";
            re.subscribers = subs;
            re.recentDelta = delta;
            re.isPlayer = false;
            re.badge = rv.tagline;
            re.rankBadge = rvRank.badge;
            ArrayPush(entries, re);
            i += 1;
        }

        // Insertion sort descending by subscribers (player wins ties)
        let n = ArraySize(entries);
        let k: Int32 = 1;
        while k < n {
            let key = entries[k];
            let j: Int32 = k - 1;
            while j >= 0 && (entries[j].subscribers < key.subscribers || (entries[j].subscribers == key.subscribers && key.isPlayer && !entries[j].isPlayer)) {
                entries[j + 1] = entries[j];
                j -= 1;
            }
            entries[j + 1] = key;
            k += 1;
        }

        // Assign 1-based positions
        let p: Int32 = 0;
        while p < n {
            entries[p].position = p + 1;
            p += 1;
        }

        return entries;
    }
}
