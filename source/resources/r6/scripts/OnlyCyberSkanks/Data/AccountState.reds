module OnlyCyberSkanks.Data

import OnlyCyberSkanks.Integrations.*

public class OnlyCyberSkanksSystem extends ScriptableSystem {
    private persistent let m_subscribers: Int32;
    private persistent let m_pendingEddies: Int32;
    private persistent let m_totalEarned: Int32;
    private persistent let m_nextPostId: Int32;
    private let m_posts: array<UploadedPost>;
    private persistent let m_uploadedHashes: array<Uint32>;
    private persistent let m_uploadedPostIds: array<Int32>;
    private persistent let m_uploadedLikes: array<Int32>;
    private persistent let m_uploadedEarnings: array<Int32>;
    private persistent let m_uploadedSubs: array<Int32>;
    private persistent let m_uploadedVibeIds: array<Int32>;
    private persistent let m_uploadedBrightness: array<Int32>;
    private persistent let m_uploadedNsfwFlags: array<Int32>;
    private persistent let m_activeWhaleReqId: Int32;
    private persistent let m_whaleReqSeq: Int32;
    private persistent let m_completedWhaleReqs: Int32;
    private persistent let m_completedWhaleReqIds: array<Int32>;
    private persistent let m_completedWhaleReqRanks: array<Int32>;
    private persistent let m_completedWhaleReqPayouts: array<Int32>;
    private persistent let m_completedWhaleReqPostIds: array<Int32>;
    private persistent let m_highestRankTier: Int32;
    private persistent let m_defeatedRivalsCount: Int32;
    private persistent let m_uploadStreak: Int32;
    private persistent let m_wordOfMouthSubs: Int32;
    private persistent let m_naFameBonusEarned: Int32;
    private persistent let m_hasAccount: Bool;
    private persistent let m_profilePhotoHash: Uint32;
    private persistent let m_unlockedOfferIds: array<Int32>;
    private persistent let m_nextContactSubGoal: Int32;
    private persistent let m_unreadContactCount: Int32;
    private persistent let m_rivalSubs: array<Int32>;
    private persistent let m_rivalDefeatedFlags: array<Int32>;
    private persistent let m_lastRivalSimGameHour: Int32;
    private persistent let m_dailyGoalDay: Int32;
    private persistent let m_dailyUploadsToday: Int32;
    private persistent let m_dailyGoalClaimed: Bool;
    private persistent let m_promoSubBoost: Bool;
    private persistent let m_promoWhaleBoost: Bool;
    private persistent let m_bestPostEarnings: Int32;
    private persistent let m_bestPostLikes: Int32;
    private persistent let m_lastUploadDay: Int32;
    private persistent let m_lastViralPushDay: Int32;

    // Meetup history & Repeat VIP tracking
    private persistent let m_completedMeetups: Int32;
    private persistent let m_completedOfferIds: array<Int32>;
    private persistent let m_completedOfferCounts: array<Int32>;

    // Rival Collab Challenge tracking (1-based rival index; 0 = none active)
    private persistent let m_activeCollabRivalIdx: Int32;
    private persistent let m_completedCollabRivals: array<Int32>;
    private persistent let m_completedCollabsCount: Int32;
    private persistent let m_repliedPhotoHashes: array<Uint32>;
    private persistent let m_promoViralBoost: Bool;

    private let m_lastMilestoneBanner: String;
    private let m_rivalLastDeltas: array<Int32>;
    private let m_activityLog: array<String>;
    private let m_cachedShots: array<ref<PhotoModeShot>>;

    public static func GetInstance(game: GameInstance) -> ref<OnlyCyberSkanksSystem> {
        return GameInstance.GetScriptableSystemsContainer(game).Get(n"OnlyCyberSkanks.Data.OnlyCyberSkanksSystem") as OnlyCyberSkanksSystem;
    }

    private func OnAttach() -> Void {
        if this.m_nextPostId <= 0 {
            this.m_nextPostId = 1;
        }
        if this.m_highestRankTier <= 0 {
            this.m_highestRankTier = 1;
        }
        if this.m_nextContactSubGoal <= 0 {
            this.m_nextContactSubGoal = this.m_subscribers + RandRange(25, 60);
        }
        this.EnsureRivalsInitialized();
        this.RefreshDailyGoalState();
        this.SimulateRivalActivity();
        this.TryQueuePendingRivalCollab();
        this.SyncProgressionFacts();
    }

    public func ClearCachedShots() -> Void {
        ArrayClear(this.m_cachedShots);
    }

    public func ResetAllProgress() -> Void {
        this.m_subscribers = 0;
        this.m_pendingEddies = 0;
        this.m_totalEarned = 0;
        this.m_nextPostId = 1;
        ArrayClear(this.m_posts);
        ArrayClear(this.m_uploadedHashes);
        ArrayClear(this.m_uploadedPostIds);
        ArrayClear(this.m_uploadedLikes);
        ArrayClear(this.m_uploadedEarnings);
        ArrayClear(this.m_uploadedSubs);
        ArrayClear(this.m_uploadedVibeIds);
        ArrayClear(this.m_uploadedBrightness);
        ArrayClear(this.m_uploadedNsfwFlags);
        this.m_activeWhaleReqId = 0;
        this.m_whaleReqSeq = 0;
        this.m_completedWhaleReqs = 0;
        ArrayClear(this.m_completedWhaleReqIds);
        ArrayClear(this.m_completedWhaleReqRanks);
        ArrayClear(this.m_completedWhaleReqPayouts);
        ArrayClear(this.m_completedWhaleReqPostIds);
        this.m_highestRankTier = 1;
        this.m_defeatedRivalsCount = 0;
        this.m_uploadStreak = 0;
        this.m_wordOfMouthSubs = 0;
        this.m_naFameBonusEarned = 0;
        this.m_hasAccount = false;
        this.m_profilePhotoHash = 0u;
        ArrayClear(this.m_unlockedOfferIds);
        this.m_nextContactSubGoal = RandRange(25, 60);
        this.m_unreadContactCount = 0;
        ArrayClear(this.m_rivalSubs);
        ArrayClear(this.m_rivalDefeatedFlags);
        this.m_lastRivalSimGameHour = 0;
        this.m_dailyGoalDay = 0;
        this.m_dailyUploadsToday = 0;
        this.m_dailyGoalClaimed = false;
        this.m_promoSubBoost = false;
        this.m_promoWhaleBoost = false;
        this.m_promoViralBoost = false;
        this.m_bestPostEarnings = 0;
        this.m_bestPostLikes = 0;
        this.m_lastUploadDay = 0;
        this.m_lastViralPushDay = 0;
        this.m_completedMeetups = 0;
        ArrayClear(this.m_completedOfferIds);
        ArrayClear(this.m_completedOfferCounts);
        this.m_activeCollabRivalIdx = 0;
        ArrayClear(this.m_completedCollabRivals);
        this.m_completedCollabsCount = 0;
        ArrayClear(this.m_repliedPhotoHashes);
        this.m_lastMilestoneBanner = "";
        ArrayClear(this.m_rivalLastDeltas);
        ArrayClear(this.m_activityLog);
        ArrayClear(this.m_cachedShots);

        this.EnsureRivalsInitialized();
        this.RefreshDailyGoalState();
        this.SyncProgressionFacts();
    }

    public func GetSubscribers() -> Int32 {
        return this.m_subscribers;
    }

    public func GetPendingEddies() -> Int32 {
        return this.m_pendingEddies;
    }

    public func GetTotalEarned() -> Int32 {
        return this.m_totalEarned;
    }

    public func GetPosts() -> array<UploadedPost> {
        return this.m_posts;
    }

    public func GetOriginalUploadCount() -> Int32 {
        return ArraySize(this.m_uploadedHashes);
    }

    public func GetTotalUploadCount() -> Int32 {
        return Max(0, this.m_nextPostId - 1);
    }

    public func GetCompletedMeetupsCount() -> Int32 {
        return this.m_completedMeetups;
    }

    public func GetOfferMeetupCount(offerId: Int32) -> Int32 {
        let idx = ArrayFindFirst(this.m_completedOfferIds, offerId);
        if idx >= 0 && idx < ArraySize(this.m_completedOfferCounts) {
            return this.m_completedOfferCounts[idx];
        }
        return 0;
    }

    public func GetRepeatVipBonusPct(offerId: Int32) -> Int32 {
        return Min(this.GetOfferMeetupCount(offerId) * 15, 60);
    }

    public func RecordCompletedMeetup(offerId: Int32, npcName: String) -> Int32 {
        this.m_completedMeetups += 1;
        let repeatCount: Int32 = 1;
        if offerId > 0 {
            let idx = ArrayFindFirst(this.m_completedOfferIds, offerId);
            if idx >= 0 && idx < ArraySize(this.m_completedOfferCounts) {
                this.m_completedOfferCounts[idx] += 1;
                repeatCount = this.m_completedOfferCounts[idx];
            } else {
                ArrayPush(this.m_completedOfferIds, offerId);
                ArrayPush(this.m_completedOfferCounts, 1);
            }
        }
        let tag = repeatCount > 1 ? s" [REPEAT VIP x\(repeatCount)]" : "";
        this.PushActivity(s"Completed VIP meetup with \(npcName)\(tag)!");
        this.SyncProgressionFacts();
        return repeatCount;
    }

    public func HasActiveCollab() -> Bool {
        if this.m_activeCollabRivalIdx <= 0 {
            return false;
        }
        let dummy: RivalCollabInfo;
        return CreatorProgression.GetCollabForRival(this.m_activeCollabRivalIdx - 1, dummy);
    }

    public func GetActiveCollab(out collab: RivalCollabInfo) -> Bool {
        if this.m_activeCollabRivalIdx <= 0 {
            return false;
        }
        return CreatorProgression.GetCollabForRival(this.m_activeCollabRivalIdx - 1, collab);
    }

    public func GetCompletedCollabsCount() -> Int32 {
        return this.m_completedCollabsCount;
    }

    private func TryTriggerRivalCollab(rivalIndex: Int32) -> String {
        if this.m_activeCollabRivalIdx > 0 {
            return "";
        }
        if ArrayContains(this.m_completedCollabRivals, rivalIndex) {
            return "";
        }
        let collab: RivalCollabInfo;
        if !CreatorProgression.GetCollabForRival(rivalIndex, collab) {
            return "";
        }
        this.m_activeCollabRivalIdx = rivalIndex + 1;
        let vibeName = CommentPool.GetVibeName(collab.requiredVibeIndex);
        this.PushActivity(s"Rival Collab DM from @\(collab.handle)! Post [\(vibeName)] for +€$\(collab.bonusEddies)");
        this.ShowContactHUDNotice(
            s"Only CyberSkanks: Collab DM from @\(collab.handle)! Upload a [\(vibeName)] photo for +€$\(collab.bonusEddies) & +\(collab.bonusSubs) subs!"
        );
        return collab.handle;
    }

    private func TryQueuePendingRivalCollab() -> Void {
        if this.m_activeCollabRivalIdx > 0 {
            return;
        }
        this.EnsureRivalsInitialized();
        let i: Int32 = 0;
        while i < ArraySize(this.m_rivalDefeatedFlags) {
            if this.m_rivalDefeatedFlags[i] == 1 && !ArrayContains(this.m_completedCollabRivals, i) {
                let collab: RivalCollabInfo;
                if CreatorProgression.GetCollabForRival(i, collab) {
                    this.m_activeCollabRivalIdx = i + 1;
                    return;
                }
            }
            i += 1;
        }
    }

    public func GetBestPostEarnings() -> Int32 {
        return this.m_bestPostEarnings;
    }

    public func GetBestPostLikes() -> Int32 {
        return this.m_bestPostLikes;
    }

    public func GetNAFameBonusEarned() -> Int32 {
        return this.m_naFameBonusEarned;
    }

    public func RecordNAFameBonus(amount: Int32) -> Void {
        if amount > 0 {
            this.m_naFameBonusEarned += amount;
            this.PushActivity(s"NA shift paid +€$\(amount) fame bonus!");
        }
    }

    public func PushActivityPublic(entry: String) -> Void {
        this.PushActivity(entry);
    }

    public func AddStalkerStageOneTip(amount: Int32) -> Void {
        if amount > 0 {
            this.m_pendingEddies += amount;
            this.PushActivity(s"@V_Watch3r dropped a +€$\(amount) superfan tip!");
        }
    }

    public func RecordStalkerVictory(bounty: Int32, bonusSubs: Int32) -> Void {
        if bounty > 0 {
            this.m_totalEarned += bounty;
        }
        if bonusSubs > 0 {
            this.m_subscribers += bonusSubs;
        }
        this.PushActivity(s"SHOWDOWN WON! Neutralized @V_Watch3r (+€$\(bounty) & +\(bonusSubs) viral subs)!");
        this.TryUnlockContactFromSubs();
        this.SyncProgressionFacts();
    }

    public func AddBonusSubscribers(amount: Int32) -> Void {
        if amount > 0 {
            this.m_subscribers += amount;
            this.m_wordOfMouthSubs += amount;
            this.PushActivity(s"Gained +\(amount) bonus subscribers!");
            this.TryUnlockContactFromSubs();
            this.SyncProgressionFacts();
        }
    }

    public func PushActivity(entry: String) -> Void {
        if StrLen(entry) == 0 {
            return;
        }
        ArrayInsert(this.m_activityLog, 0, entry);
        if ArraySize(this.m_activityLog) > 6 {
            ArrayResize(this.m_activityLog, 6);
        }
    }

    public func GetActivityLog() -> array<String> {
        return this.m_activityLog;
    }

    public func SetCachedShots(shots: array<ref<PhotoModeShot>>) -> Void {
        this.m_cachedShots = shots;
    }

    public func GetCachedShots() -> array<ref<PhotoModeShot>> {
        return this.m_cachedShots;
    }

    public func RefreshDailyGoalState() -> Void {
        let timeSys = GameInstance.GetTimeSystem(this.GetGameInstance());
        if !IsDefined(timeSys) {
            return;
        }
        let today = GameTime.Days(timeSys.GetGameTime());
        let todayOneBased = today + 1;
        if this.m_dailyGoalDay != today {
            this.m_dailyGoalDay = today;
            this.m_dailyUploadsToday = 0;
            this.m_dailyGoalClaimed = false;
        }

        // Decay upload streak if V goes 2+ in-game days without posting
        if this.m_uploadStreak > 0 {
            if this.m_lastUploadDay <= 0 {
                this.m_lastUploadDay = todayOneBased;
            } else if (todayOneBased - this.m_lastUploadDay) >= 2 {
                this.m_uploadStreak = 0;
                this.PushActivity("Upload streak expired (2+ in-game days without posting).");
            }
        }
    }

    public func CanUseViralPushToday() -> Bool {
        let timeSys = GameInstance.GetTimeSystem(this.GetGameInstance());
        if !IsDefined(timeSys) {
            return true;
        }
        let todayOneBased = GameTime.Days(timeSys.GetGameTime()) + 1;
        return this.m_lastViralPushDay != todayOneBased;
    }

    public func GetDailyUploadsToday() -> Int32 {
        this.RefreshDailyGoalState();
        return this.m_dailyUploadsToday;
    }

    public func GetDailyGoalTarget() -> Int32 {
        return 2;
    }

    public func GetDailyGoalReward() -> Int32 {
        return 300;
    }

    public func IsDailyGoalComplete() -> Bool {
        this.RefreshDailyGoalState();
        return this.m_dailyGoalClaimed;
    }

    public func HasPromoSubBoost() -> Bool {
        return this.m_promoSubBoost;
    }

    public func HasPromoWhaleBoost() -> Bool {
        return this.m_promoWhaleBoost;
    }

    public func HasPromoViralBoost() -> Bool {
        return this.m_promoViralBoost;
    }

    private func TrySpendEddies(cost: Int32, out errMsg: String) -> Bool {
        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        if !IsDefined(player) {
            errMsg = "Player not available.";
            return false;
        }
        let ts = GameInstance.GetTransactionSystem(game);
        let eddies = ts.GetItemQuantity(player, MarketSystem.Money());
        if eddies < cost {
            errMsg = s"Not enough eddies! Need €$\(cost) (you have €$\(eddies)).";
            return false;
        }
        ts.RemoveItem(player, MarketSystem.Money(), cost);
        return true;
    }

    // Promo 1: Jig-Jig Street Ad (€$150) -> +50% subscribers on next upload
    public func BuyJigJigAd(out resultMsg: String) -> Bool {
        if this.m_promoSubBoost {
            resultMsg = "Jig-Jig Street Ad is already active for your next upload!";
            return false;
        }
        if !this.TrySpendEddies(150, resultMsg) {
            return false;
        }
        this.m_promoSubBoost = true;
        this.PushActivity("Bought Jig-Jig Street Ad (€$150) -> +50% subs next upload!");
        resultMsg = "Jig-Jig Street Ad active! Your next upload earns +50% subscribers.";
        return true;
    }

    // Promo 2: Corpo Feed Feature (€$350) -> Guarantees a high-tipping Corpo Whale on next upload
    public func BuyCorpoFeature(out resultMsg: String) -> Bool {
        if this.m_promoWhaleBoost {
            resultMsg = "Corpo Feed Feature is already active for your next upload!";
            return false;
        }
        if !this.TrySpendEddies(350, resultMsg) {
            return false;
        }
        this.m_promoWhaleBoost = true;
        this.PushActivity("Bought Corpo Feed Feature (€$350) -> Guaranteed Corpo Whale next upload!");
        resultMsg = "Corpo Feed Feature active! Next upload guarantees a high-tipping Corpo Whale.";
        return true;
    }

    // Promo 3: Viral Bot Push (€$750) -> Massive burst of subscribers on your next photo upload (1x per in-game day)
    public func BuyViralPush(out resultMsg: String) -> Bool {
        if this.m_promoViralBoost {
            resultMsg = "Viral Push is already active for your next upload!";
            return false;
        }
        if !this.CanUseViralPushToday() {
            resultMsg = "Viral Push already used today! Wait until tomorrow (in-game) to run another push.";
            return false;
        }
        if !this.TrySpendEddies(750, resultMsg) {
            return false;
        }
        let timeSys = GameInstance.GetTimeSystem(this.GetGameInstance());
        if IsDefined(timeSys) {
            this.m_lastViralPushDay = GameTime.Days(timeSys.GetGameTime()) + 1;
        }
        this.m_promoViralBoost = true;
        this.PushActivity("Bought Viral Push (€$750) -> Massive sub burst on next upload!");
        resultMsg = "Viral Push active! Your next photo upload will trigger a massive viral subscriber burst.";
        return true;
    }

    // Returns a summary of the rival immediately above V on the leaderboard.
    public func GetNextRivalSummary() -> String {
        let entries = this.GetLeaderboard();
        let total = ArraySize(entries);
        let i: Int32 = 0;
        while i < total {
            if entries[i].isPlayer {
                if i == 0 {
                    return "#1 IN NIGHT CITY — Defend your crown!";
                }
                let target = entries[i - 1];
                let gap = Max(1, (target.subscribers - this.m_subscribers) + 1);
                return s"Next Target: \(target.handle) (#\(target.position)) — \(gap) subs to pass";
            }
            i += 1;
        }
        return "Keep uploading to climb the charts!";
    }

    public func GetUnlockedOffers() -> array<MeetupOffer> {
        let game = this.GetGameInstance();
        let offers: array<MeetupOffer>;
        for id in this.m_unlockedOfferIds {
            let o: MeetupOffer;
            if ContactPool.GetOfferById(id, o) {
                o.npcName = NABridge.ResolveClientName(game, o.subd, o.clientID, o.npcName);
                let repeatPct = this.GetRepeatVipBonusPct(o.id);
                if repeatPct > 0 {
                    o.vipBonusEddies = (o.vipBonusEddies * (100 + repeatPct)) / 100;
                }
                ArrayPush(offers, o);
            }
        }
        return offers;
    }

    public func GetUnreadContactCount() -> Int32 {
        return this.m_unreadContactCount;
    }

    public func MarkContactsRead() -> Void {
        this.m_unreadContactCount = 0;
    }

    public func GetNextContactSubGoal() -> Int32 {
        return this.m_nextContactSubGoal;
    }

    public func RemoveUnlockedOffer(offerId: Int32) -> Void {
        let idx = ArrayFindFirst(this.m_unlockedOfferIds, offerId);
        if idx >= 0 {
            ArrayErase(this.m_unlockedOfferIds, idx);
        }
    }

    private func ShowContactHUDNotice(message: String) -> Void {
        let game = this.GetGameInstance();
        let bbSys = GameInstance.GetBlackboardSystem(game);
        if !IsDefined(bbSys) {
            return;
        }
        let bb = bbSys.Get(GetAllBlackboardDefs().UI_Notifications);
        if !IsDefined(bb) {
            return;
        }
        let msg: SimpleScreenMessage;
        msg.isShown = true;
        msg.duration = 6.0;
        msg.message = message;
        bb.SetVariant(GetAllBlackboardDefs().UI_Notifications.WarningMessage, ToVariant(msg), true);
    }

    // Grants a new fan meetup contact as subscriber count climbs (with small randomness).
    public func TryUnlockContactFromSubs() -> String {
        if this.m_nextContactSubGoal <= 0 {
            this.m_nextContactSubGoal = this.m_subscribers + RandRange(25, 60);
        }
        if this.m_subscribers < this.m_nextContactSubGoal {
            return "";
        }

        let game = this.GetGameInstance();
        let rank = this.GetCurrentRank();
        let bedCred = NABridge.GetBedCredLevel(game);
        // Set next randomized subscriber threshold (scales gently with rank)
        this.m_nextContactSubGoal = this.m_subscribers + RandRange(45, 115) + (rank.tier * 35);

        // Filter to Negotiable Affection NPCs that are alive, match sexuality preference, and meet Rank/BedCred
        let all = ContactPool.GenerateOffers();
        let eligible: array<MeetupOffer>;
        for o in all {
            if !ArrayContains(this.m_unlockedOfferIds, o.id)
                && o.minRankTier <= rank.tier
                && o.minBedCred <= bedCred
            {
                let resSubd: Int32 = o.subd;
                let resClientID: Int32 = o.clientID;
                let resName: String = o.npcName;
                if NABridge.ResolveAreaClientForOffer(game, o, 0, resSubd, resClientID, resName) || !NABridge.IsInstalled() {
                    o.subd = resSubd;
                    o.clientID = resClientID;
                    o.npcName = resName;
                    ArrayPush(eligible, o);
                }
            }
        }

        if ArraySize(eligible) == 0 {
            return "";
        }

        let picked = eligible[RandRange(0, ArraySize(eligible))];

        ArrayInsert(this.m_unlockedOfferIds, 0, picked.id);
        if ArraySize(this.m_unlockedOfferIds) > 6 {
            ArrayResize(this.m_unlockedOfferIds, 6);
        }
        this.m_unreadContactCount += 1;
        this.PushActivity(s"New meetup DM from \(picked.npcName) [\(picked.clientTier)]!");

        this.ShowContactHUDNotice(
            s"Only CyberSkanks: New meetup DM from \(picked.npcName) [\(picked.clientTier)]! Check CONTACT."
        );
        return picked.npcName;
    }

    public func GetUploadStreak() -> Int32 {
        this.RefreshDailyGoalState();
        return this.m_uploadStreak;
    }

    public func GetStreakBonusPct() -> Int32 {
        this.RefreshDailyGoalState();
        return this.m_uploadStreak * 5;
    }

    public func GetCurrentRank() -> CreatorRankInfo {
        return CreatorProgression.ResolveRank(this.m_subscribers, this.GetOriginalUploadCount());
    }

    public func HasNextRank() -> Bool {
        let rank = this.GetCurrentRank();
        return CreatorProgression.HasNextRank(rank.tier);
    }

    public func GetNextRank() -> CreatorRankInfo {
        let rank = this.GetCurrentRank();
        return CreatorProgression.GetNextRank(rank.tier);
    }

    public func GetLeaderboardPosition() -> Int32 {
        this.EnsureRivalsInitialized();
        return CreatorProgression.GetPlayerLeaderboardPosition(this.m_subscribers, this.m_rivalSubs);
    }

    public func GetLeaderboard() -> array<LeaderboardEntry> {
        this.EnsureRivalsInitialized();
        let rank = this.GetCurrentRank();
        return CreatorProgression.BuildLiveLeaderboard(
            this.m_subscribers,
            rank.badge,
            this.m_rivalSubs,
            this.m_rivalLastDeltas
        );
    }

    public func EnsureRivalsInitialized() -> Void {
        let rivals = CreatorProgression.GetRivalsAscending();
        let count = ArraySize(rivals);
        while ArraySize(this.m_rivalSubs) < count {
            let idx = ArraySize(this.m_rivalSubs);
            ArrayPush(this.m_rivalSubs, rivals[idx].subscribers);
        }
        while ArraySize(this.m_rivalDefeatedFlags) < count {
            let idx = ArraySize(this.m_rivalDefeatedFlags);
            ArrayPush(this.m_rivalDefeatedFlags, this.m_subscribers > this.m_rivalSubs[idx] ? 1 : 0);
        }
        while ArraySize(this.m_rivalLastDeltas) < count {
            ArrayPush(this.m_rivalLastDeltas, 0);
        }
    }

    // Advances rival creators' subscriber counts over in-game time so they climb ranks too.
    public func SimulateRivalActivity() -> Void {
        this.EnsureRivalsInitialized();
        let game = this.GetGameInstance();
        let timeSys = GameInstance.GetTimeSystem(game);
        if !IsDefined(timeSys) {
            return;
        }

        let now = timeSys.GetGameTime();
        let currentHour = (GameTime.Days(now) * 24) + GameTime.Hours(now);
        if this.m_lastRivalSimGameHour <= 0 || currentHour < this.m_lastRivalSimGameHour {
            this.m_lastRivalSimGameHour = currentHour;
            return;
        }

        let elapsedHours = currentHour - this.m_lastRivalSimGameHour;
        if elapsedHours < 4 {
            return;
        }

        // Cap simulation step to 72 in-game hours so long sleeps don't create unfair spikes
        let simHours = Min(elapsedHours, 72);
        let posBefore = this.GetLeaderboardPosition();
        let rivals = CreatorProgression.GetRivalsAscending();
        let count = ArraySize(rivals);
        let i: Int32 = 0;

        while i < count {
            let rv = rivals[i];
            let curSubs = this.m_rivalSubs[i];
            if curSubs < rv.maxSubscribers {
                let baseGain = Max(1, (rv.dailyGrowthBase * simHours) / 24);
                let variance = RandRange(55, 155);
                let gain = Max(1, (baseGain * variance) / 100);
                // 10% chance a rival lands a viral drop
                if RandRange(0, 100) < 10 {
                    gain = (gain * 165) / 100;
                }
                let newSubs = Min(rv.maxSubscribers, curSubs + gain);
                this.m_rivalLastDeltas[i] = newSubs - curSubs;
                this.m_rivalSubs[i] = newSubs;
            } else {
                this.m_rivalLastDeltas[i] = 0;
            }
            i += 1;
        }

        this.m_lastRivalSimGameHour = currentHour;
        this.SyncProgressionFacts();

        let posAfter = this.GetLeaderboardPosition();
        if posAfter > posBefore && this.m_subscribers > 0 {
            this.PushActivity(s"Rivals climbed! You dropped to #\(posAfter).");
            this.ShowContactHUDNotice(
                s"Only CyberSkanks: Rivals are climbing! You dropped to #\(posAfter) — upload a photo to reclaim your spot!"
            );
        }
    }

    public func GetLastMilestoneBanner() -> String {
        return this.m_lastMilestoneBanner;
    }

    public func GetWordOfMouthSubs() -> Int32 {
        return this.m_wordOfMouthSubs;
    }

    public func HasAccount() -> Bool {
        return this.m_hasAccount;
    }

    public func GetProfilePhotoHash() -> Uint32 {
        return this.m_profilePhotoHash;
    }

    public func SetProfilePhotoHash(pathHash: Uint32) -> Void {
        if pathHash != 0u {
            this.m_profilePhotoHash = pathHash;
        }
    }

    public func CompleteLogin(profilePhotoHash: Uint32) -> Void {
        this.m_hasAccount = true;
        if profilePhotoHash != 0u {
            this.m_profilePhotoHash = profilePhotoHash;
        }
        this.SyncProgressionFacts();
    }

    // Called by NegotiableAffectionBridge when V finishes a good NA shift.
    public func RecordWordOfMouthFromShift(shiftEarnings: Int32) -> Int32 {
        let rank = this.GetCurrentRank();
        let earningsFactor = Max(0, shiftEarnings / 150);
        let gained = Clamp(10 + earningsFactor + (rank.tier * 4), 10, 120);
        this.m_subscribers += gained;
        this.m_wordOfMouthSubs += gained;
        this.TryUnlockContactFromSubs();
        this.SyncProgressionFacts();
        return gained;
    }

    public func HasUploadedShot(pathHash: Uint32) -> Bool {
        if pathHash == 0u {
            return false;
        }
        return ArrayContains(this.m_uploadedHashes, pathHash);
    }

    // Removes a published photo from the Gallery so it returns to the Upload tab to be re-uploaded.
    public func RemovePublishedPhoto(pathHash: Uint32) -> Bool {
        if pathHash == 0u {
            return false;
        }
        let idx = ArrayFindFirst(this.m_uploadedHashes, pathHash);
        if idx < 0 {
            return false;
        }

        this.EnsureUploadedStatsAligned();
        let lostSubs = this.m_uploadedSubs[idx];
        this.m_subscribers = Max(0, this.m_subscribers - lostSubs);
        ArrayErase(this.m_uploadedHashes, idx);
        ArrayErase(this.m_uploadedPostIds, idx);
        ArrayErase(this.m_uploadedLikes, idx);
        ArrayErase(this.m_uploadedEarnings, idx);
        ArrayErase(this.m_uploadedSubs, idx);
        ArrayErase(this.m_uploadedVibeIds, idx);
        ArrayErase(this.m_uploadedBrightness, idx);
        ArrayErase(this.m_uploadedNsfwFlags, idx);

        let pIdx: Int32 = ArraySize(this.m_posts) - 1;
        while pIdx >= 0 {
            if this.m_posts[pIdx].screenshotPathHash == pathHash {
                ArrayErase(this.m_posts, pIdx);
            }
            pIdx -= 1;
        }

        let rIdx = ArrayFindFirst(this.m_repliedPhotoHashes, pathHash);
        if rIdx >= 0 {
            ArrayErase(this.m_repliedPhotoHashes, rIdx);
        }

        if this.m_profilePhotoHash == pathHash {
            this.m_profilePhotoHash = 0u;
        }

        this.PushActivity(s"Removed photo from Gallery (returned to Uploads, -\(lostSubs) subs).");
        this.SyncProgressionFacts();
        return true;
    }

    public func HasRepliedToPhoto(pathHash: Uint32) -> Bool {
        if pathHash == 0u {
            return false;
        }
        return ArrayContains(this.m_repliedPhotoHashes, pathHash);
    }

    // Posts a single creator reply from V onto a published photo (strictly 1 reply per photo)
    // and awards a one-time fan engagement bonus (+3..8 + rank subs & +€$50..120 + rank*20 tips).
    public func PostCreatorReply(
        pathHash: Uint32,
        replyBody: String,
        out gainedSubs: Int32,
        out gainedEddies: Int32
    ) -> Bool {
        gainedSubs = 0;
        gainedEddies = 0;
        if pathHash == 0u || StrLen(replyBody) == 0 || this.HasRepliedToPhoto(pathHash) {
            return false;
        }

        let reply: PostComment;
        reply.author = "V [CREATOR]";
        reply.body = replyBody;
        reply.tipAmount = 0;

        let i: Int32 = 0;
        while i < ArraySize(this.m_posts) {
            if this.m_posts[i].screenshotPathHash == pathHash {
                ArrayPush(this.m_posts[i].comments, reply);
                break;
            }
            i += 1;
        }

        ArrayPush(this.m_repliedPhotoHashes, pathHash);
        let rank = this.GetCurrentRank();
        gainedSubs = RandRange(3, 9) + rank.tier;
        gainedEddies = OCSSettings.ScaleEddies(this.GetGameInstance(), RandRange(25, 61) + (rank.tier * 10));
        this.m_subscribers += gainedSubs;
        let uploadIdx = ArrayFindFirst(this.m_uploadedHashes, pathHash);
        if uploadIdx >= 0 {
            this.EnsureUploadedStatsAligned();
            this.m_uploadedSubs[uploadIdx] += gainedSubs;
        }
        this.m_pendingEddies += gainedEddies;
        this.PushActivity(s"Replied to fans (+€$\(gainedEddies) tips, +\(gainedSubs) subs)!");
        this.TryUnlockContactFromSubs();
        this.SyncProgressionFacts();
        return true;
    }

    private func EnsureUploadedStatsAligned() -> Void {
        let count = ArraySize(this.m_uploadedHashes);
        while ArraySize(this.m_uploadedPostIds) < count {
            ArrayPush(this.m_uploadedPostIds, 0);
        }
        while ArraySize(this.m_uploadedLikes) < count {
            ArrayPush(this.m_uploadedLikes, 0);
        }
        while ArraySize(this.m_uploadedEarnings) < count {
            ArrayPush(this.m_uploadedEarnings, 0);
        }
        while ArraySize(this.m_uploadedSubs) < count {
            ArrayPush(this.m_uploadedSubs, 0);
        }
        while ArraySize(this.m_uploadedVibeIds) < count {
            ArrayPush(this.m_uploadedVibeIds, 0);
        }
        while ArraySize(this.m_uploadedBrightness) < count {
            ArrayPush(this.m_uploadedBrightness, 0);
        }
        while ArraySize(this.m_uploadedNsfwFlags) < count {
            ArrayPush(this.m_uploadedNsfwFlags, 0);
        }
    }

    public func IsPhotoNSFW(pathHash: Uint32) -> Bool {
        if pathHash == 0u {
            return false;
        }
        let idx = ArrayFindFirst(this.m_uploadedHashes, pathHash);
        if idx >= 0 {
            this.EnsureUploadedStatsAligned();
            return this.m_uploadedNsfwFlags[idx] == 1;
        }
        return false;
    }

    public func GetSFWUploadCount() -> Int32 {
        this.EnsureUploadedStatsAligned();
        let total: Int32 = 0;
        for f in this.m_uploadedNsfwFlags {
            if f == 0 {
                total += 1;
            }
        }
        return total;
    }

    public func GetNSFWUploadCount() -> Int32 {
        this.EnsureUploadedStatsAligned();
        let total: Int32 = 0;
        for f in this.m_uploadedNsfwFlags {
            if f == 1 {
                total += 1;
            }
        }
        return total;
    }

    public func GetActiveWhaleSpicyRequest(out req: WhaleSpicyRequest) -> Bool {
        if this.m_activeWhaleReqId <= 0 {
            return false;
        }
        let rank = this.GetCurrentRank();
        req = CommentPool.GetWhaleSpicyRequest(this.m_activeWhaleReqId, rank.tier);
        return true;
    }

    public func GetCompletedWhaleRequestsCount() -> Int32 {
        return this.m_completedWhaleReqs;
    }

    public func GetWhaleSpicyRequestHistoryCount() -> Int32 {
        return ArraySize(this.m_completedWhaleReqIds);
    }

    public func GetCompletedWhaleSpicyRequest(
        index: Int32,
        out req: WhaleSpicyRequest,
        out payout: Int32,
        out postId: Int32
    ) -> Bool {
        if index < 0
            || index >= ArraySize(this.m_completedWhaleReqIds)
            || index >= ArraySize(this.m_completedWhaleReqRanks)
            || index >= ArraySize(this.m_completedWhaleReqPayouts)
            || index >= ArraySize(this.m_completedWhaleReqPostIds) {
            return false;
        }

        req = CommentPool.GetWhaleSpicyRequest(
            this.m_completedWhaleReqIds[index],
            this.m_completedWhaleReqRanks[index]
        );
        payout = this.m_completedWhaleReqPayouts[index];
        postId = this.m_completedWhaleReqPostIds[index];
        return true;
    }

    private func TrySpawnWhaleSpicyRequest(justPostedNSFW: Bool) -> String {
        if this.m_activeWhaleReqId > 0 || this.GetOriginalUploadCount() < 1 {
            return "";
        }
        // 35% chance a Corpo Whale DMs V asking for a SPICY Vault drop after an original upload
        let chance = 35;
        if RandRange(0, 100) >= chance {
            return "";
        }
        this.m_whaleReqSeq += 1;
        this.m_activeWhaleReqId = this.m_whaleReqSeq;
        let rank = this.GetCurrentRank();
        let req = CommentPool.GetWhaleSpicyRequest(this.m_activeWhaleReqId, rank.tier);
        let reqVibe = CommentPool.GetVibeName(req.requiredVibeIndex);
        let scaledCash = OCSSettings.ScaleEddies(this.GetGameInstance(), req.bonusEddies);
        this.PushActivity(s"Whale Spicy DM from @\(req.whaleHandle): SPICY [\(reqVibe)] for +€$\(scaledCash)!");
        return req.whaleHandle;
    }

    public func GetPhotoBrightnessLevel(pathHash: Uint32) -> Int32 {
        if pathHash == 0u {
            return 0;
        }
        let idx = ArrayFindFirst(this.m_uploadedHashes, pathHash);
        if idx >= 0 {
            this.EnsureUploadedStatsAligned();
            return Clamp(this.m_uploadedBrightness[idx], 0, 3);
        }
        return 0;
    }

    public func SetPhotoBrightnessLevel(pathHash: Uint32, level: Int32) -> Void {
        if pathHash == 0u {
            return;
        }
        let idx = ArrayFindFirst(this.m_uploadedHashes, pathHash);
        if idx >= 0 {
            this.EnsureUploadedStatsAligned();
            this.m_uploadedBrightness[idx] = Clamp(level, 0, 3);
        }
    }

    public func FindPostByPhotoHash(pathHash: Uint32, out foundPost: UploadedPost) -> Bool {
        if pathHash == 0u {
            return false;
        }
        for p in this.m_posts {
            if p.screenshotPathHash == pathHash {
                foundPost = p;
                return true;
            }
        }

        // Fall back to persistent numeric stats so Gallery posts keep likes, earnings & vibe across save/load
        let idx = ArrayFindFirst(this.m_uploadedHashes, pathHash);
        if idx >= 0 {
            this.EnsureUploadedStatsAligned();
            if this.m_uploadedPostIds[idx] > 0 {
                let archived: UploadedPost;
                archived.id = this.m_uploadedPostIds[idx];
                archived.likes = this.m_uploadedLikes[idx];
                archived.earnings = this.m_uploadedEarnings[idx];
                archived.isNSFW = this.m_uploadedNsfwFlags[idx] == 1;
                archived.caption = CommentPool.GetVibeCaptionForFeed(this.m_uploadedVibeIds[idx], archived.isNSFW, idx);
                archived.screenshotPathHash = pathHash;
                archived.isRealPhoto = true;
                foundPost = archived;
                return true;
            }
        }
        return false;
    }

    public func SyncProgressionFacts() -> Void {
        let game = this.GetGameInstance();
        let qs = GameInstance.GetQuestsSystem(game);
        if !IsDefined(qs) {
            return;
        }

        let rank = this.GetCurrentRank();
        let pos = this.GetLeaderboardPosition();
        qs.SetFact(n"ocs_rank", rank.tier);
        qs.SetFact(n"ocs_subscribers", this.m_subscribers);
        qs.SetFact(n"ocs_leaderboard_pos", pos);
        qs.SetFact(n"ocs_original_uploads", this.GetOriginalUploadCount());
        qs.SetFact(n"ocs_completed_meetups", this.m_completedMeetups);
    }

    public func UploadPhotoModeShot(shot: ref<PhotoModeShot>) -> UploadedPost {
        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        let streetCred = this.GetStreetCred(player);
        let rankBefore = this.GetCurrentRank();

        this.RefreshDailyGoalState();
        let isOriginal = !this.HasUploadedShot(shot.pathHash);
        let originalBonus: Int32 = isOriginal ? 150 : 0;

        if isOriginal {
            this.m_uploadStreak = Min(this.m_uploadStreak + 1, 5);
            let streakTimeSys = GameInstance.GetTimeSystem(game);
            if IsDefined(streakTimeSys) {
                this.m_lastUploadDay = GameTime.Days(streakTimeSys.GetGameTime()) + 1;
            }
        } else {
            this.m_uploadStreak = 0;
        }

        let usedWhalePromo = this.m_promoWhaleBoost;
        let usedSubPromo = this.m_promoSubBoost;
        let usedViralPromo = this.m_promoViralBoost;
        this.m_promoWhaleBoost = false;
        this.m_promoSubBoost = false;
        this.m_promoViralBoost = false;

        let commentCount = RandRange(2, 5);
        let comments = CommentPool.GenerateCommentsForFeed(
            commentCount,
            streetCred,
            rankBefore.tier,
            rankBefore.tipChanceBonus,
            usedWhalePromo,
            shot.vibeIndex,
            shot.isNSFW
        );

        let tipTotal: Int32 = 0;
        for c in comments {
            tipTotal += c.tipAmount;
        }

        let baseNewSubs = RandRange(8, 18) + (streetCred / 4) + (isOriginal ? 8 : 0);
        let viralBoost = Min(this.m_subscribers / 25, 220);
        let rankSubScale = 100 + ((rankBefore.tier - 1) * 18);
        let newSubs = ((baseNewSubs * rankSubScale) / 100) + viralBoost;
        // SFW = Public viral teaser (+40% subs, 0.65x cash); NSFW = Paid VIP vault (0.65x subs, +45% cash)
        if shot.isNSFW {
            newSubs = Max(1, (newSubs * 65) / 100);
        } else {
            newSubs = (newSubs * 140) / 100;
        }
        if usedSubPromo {
            newSubs = (newSubs * 150) / 100;
        }
        let viralPushSubs: Int32 = 0;
        if usedViralPromo {
            viralPushSubs = RandRange(110, 181) + (rankBefore.tier * 20);
            newSubs += viralPushSubs;
        }
        this.m_subscribers += newSubs;

        if shot.pathHash != 0u && isOriginal {
            ArrayPush(this.m_uploadedHashes, shot.pathHash);
        }

        // Daily Creator Goal (2 original uploads per in-game day -> +€$300 & +25 subs)
        this.RefreshDailyGoalState();
        let dailyBonus: Int32 = 0;
        let completedDailyNow = false;
        if isOriginal {
            this.m_dailyUploadsToday += 1;
            if !this.m_dailyGoalClaimed && this.m_dailyUploadsToday >= this.GetDailyGoalTarget() {
                this.m_dailyGoalClaimed = true;
                dailyBonus = OCSSettings.ScaleEddies(game, this.GetDailyGoalReward());
                this.m_subscribers += 25;
                completedDailyNow = true;
            }
        }

        let likes = RandRange(20, 75) + (this.m_subscribers / 3);
        // NA-matched payout curve: grounded base + subscriber scaling + Street Cred (+1%/lv) + Body (+2%/pt) + Night (+15%) + Rank/Streak
        let basePhoto = isOriginal ? 140 : 75;
        let subBonus = Min(this.m_subscribers / 6, 450);
        let rawEarnings = basePhoto + subBonus + (tipTotal / 2);

        let bodyBonusPct: Int32 = 0;
        let playerObj = GetPlayer(game);
        if IsDefined(playerObj) {
            let bodyStat = Cast<Int32>(GameInstance.GetStatsSystem(game).GetStatValue(Cast<StatsObjectID>(playerObj.GetEntityID()), gamedataStatType.Strength));
            bodyBonusPct = Clamp(bodyStat, 0, 20) * 2;
        }
        let nightBonusPct: Int32 = 0;
        let tSys = GameInstance.GetTimeSystem(game);
        if IsDefined(tSys) {
            let hr = GameTime.Hours(tSys.GetGameTime());
            if hr >= 18 || hr < 3 {
                nightBonusPct = 15;
            }
        }
        let scBonusPct = Clamp(streetCred, 0, 50);
        let naSilentBonusPct = NABridge.GetSilentNACashMultiplierBonusPct(game);
        let naGlobalScalePct = NABridge.GetSilentNAGlobalPayScalePct(game);
        let totalMultiplierPct = rankBefore.payoutMultiplierPct + this.GetStreakBonusPct() + scBonusPct + bodyBonusPct + nightBonusPct + naSilentBonusPct;
        let feedCashPct = shot.isNSFW ? 145 : 65;
        let postEarnings = OCSSettings.ScaleEddies(game, (((((rawEarnings * totalMultiplierPct) / 100) * naGlobalScalePct) / 100) * feedCashPct) / 100);

        let milestoneBanner = "";
        let milestoneBonus: Int32 = dailyBonus;

        if viralPushSubs > 0 {
            milestoneBanner = s"VIRAL PUSH HIT (+\(viralPushSubs) Bonus Subs)!";
            this.PushActivity(s"Viral Push hit on upload -> +\(viralPushSubs) bonus subscribers!");
        }

        if completedDailyNow {
            if StrLen(milestoneBanner) > 0 {
                milestoneBanner += "  |  ";
            }
            milestoneBanner += s"DAILY GOAL COMPLETE (+€$\(dailyBonus), +25 Subs)!";
            this.PushActivity(s"Daily Goal complete! +€$\(dailyBonus) & +25 subs");
        }

        // Check if this upload completes an active Rival Collab Challenge
        let activeCollab: RivalCollabInfo;
        if isOriginal && this.GetActiveCollab(activeCollab) && shot.vibeIndex == activeCollab.requiredVibeIndex {
            this.m_activeCollabRivalIdx = 0;
            ArrayPush(this.m_completedCollabRivals, activeCollab.rivalIndex);
            this.m_completedCollabsCount += 1;
            let collabCash = OCSSettings.ScaleEddies(game, activeCollab.bonusEddies);
            milestoneBonus += collabCash;
            this.m_subscribers += activeCollab.bonusSubs;

            let collabShout: PostComment;
            collabShout.author = activeCollab.handle;
            collabShout.body = activeCollab.shoutoutComment;
            collabShout.tipAmount = collabCash / 4;
            ArrayInsert(comments, 0, collabShout);

            if StrLen(milestoneBanner) > 0 {
                milestoneBanner += "  |  ";
            }
            milestoneBanner += s"COLLAB COMPLETE w/ @\(activeCollab.handle) (+€$\(collabCash), +\(activeCollab.bonusSubs) Subs)!";
            this.PushActivity(s"Collab w/ @\(activeCollab.handle) complete! +€$\(collabCash) & +\(activeCollab.bonusSubs) subs");
            this.TryQueuePendingRivalCollab();
        }

        // Check if this NSFW upload fulfills an active Whale Spicy Request
        let whaleReq: WhaleSpicyRequest;
        let fulfilledWhaleNow = false;
        let fulfilledWhaleCash: Int32 = 0;
        if isOriginal && shot.isNSFW && this.GetActiveWhaleSpicyRequest(whaleReq) && shot.vibeIndex == whaleReq.requiredVibeIndex {
            this.m_activeWhaleReqId = 0;
            this.m_completedWhaleReqs += 1;
            fulfilledWhaleNow = true;
            fulfilledWhaleCash = OCSSettings.ScaleEddies(game, whaleReq.bonusEddies);
            milestoneBonus += fulfilledWhaleCash;

            let whaleShout: PostComment;
            whaleShout.author = whaleReq.whaleHandle;
            whaleShout.body = whaleReq.shoutoutComment;
            whaleShout.tipAmount = fulfilledWhaleCash;
            ArrayInsert(comments, 0, whaleShout);

            if StrLen(milestoneBanner) > 0 {
                milestoneBanner += "  |  ";
            }
            milestoneBanner += s"WHALE SPICY REQUEST FILLED by @\(whaleReq.whaleHandle) (+€$\(fulfilledWhaleCash))!";
            this.PushActivity(s"Filled @\(whaleReq.whaleHandle)'s SPICY request (+€$\(fulfilledWhaleCash))!");
        } else if isOriginal {
            let newWhaleHandle = this.TrySpawnWhaleSpicyRequest(shot.isNSFW);
            if StrLen(newWhaleHandle) > 0 {
                if StrLen(milestoneBanner) > 0 {
                    milestoneBanner += "  |  ";
                }
                milestoneBanner += s"NEW WHALE SPICY REQUEST FROM @\(newWhaleHandle)!";
            }
        }

        this.SimulateRivalActivity();

        // Check for newly overtaken rivals on the Night City leaderboard
        let rivals = CreatorProgression.GetRivalsAscending();
        let rvCount = ArraySize(rivals);
        let rvIdx: Int32 = 0;
        while rvIdx < rvCount {
            if this.m_rivalDefeatedFlags[rvIdx] == 0 && this.m_subscribers > this.m_rivalSubs[rvIdx] {
                this.m_rivalDefeatedFlags[rvIdx] = 1;
                this.m_defeatedRivalsCount += 1;
                let passedRival = rivals[rvIdx];
                let defeatCash = OCSSettings.ScaleEddies(game, passedRival.defeatBonus);
                milestoneBonus += defeatCash;
                this.PushActivity(s"Passed @\(passedRival.handle) (+€$\(defeatCash))!");

                let callout: PostComment;
                callout.author = passedRival.handle;
                callout.body = passedRival.calloutComment;
                callout.tipAmount = 0;
                ArrayInsert(comments, 0, callout);

                if StrLen(milestoneBanner) > 0 {
                    milestoneBanner += "  |  ";
                }
                milestoneBanner += s"PASSED @\(passedRival.handle) (+€$\(defeatCash))!";
                let collabHandle = this.TryTriggerRivalCollab(rvIdx);
                if StrLen(collabHandle) > 0 {
                    milestoneBanner += s"  |  COLLAB DM FROM @\(collabHandle)!";
                }
            }
            rvIdx += 1;
        }

        // Check for creator rank up
        let rankAfter = this.GetCurrentRank();
        if rankAfter.tier > this.m_highestRankTier {
            let bedCredAwarded: Int32 = 0;
            let rankRewardTotal: Int32 = 0;
            let t = this.m_highestRankTier + 1;
            while t <= rankAfter.tier {
                let tierInfo = CreatorProgression.GetRankByTier(t);
                let tierCash = OCSSettings.ScaleEddies(game, tierInfo.milestoneReward);
                milestoneBonus += tierCash;
                rankRewardTotal += tierCash;
                bedCredAwarded += NABridge.AwardRankUpBedCred(game, t);
                t += 1;
            }
            this.m_highestRankTier = rankAfter.tier;

            if StrLen(milestoneBanner) > 0 {
                milestoneBanner += "  |  ";
            }
            let bcNote = bedCredAwarded > 0 ? s", +\(bedCredAwarded) BedCred" : "";
            milestoneBanner += s"RANK UP: \(rankAfter.badge) \(rankAfter.title) (+€$\(rankRewardTotal)\(bcNote))!";
            this.PushActivity(s"Ranked up to \(rankAfter.badge) \(rankAfter.title)!");
        }

        // Check if subscriber growth unlocked a new Contact Me fan DM
        let newContactName = this.TryUnlockContactFromSubs();
        if StrLen(newContactName) > 0 {
            if StrLen(milestoneBanner) > 0 {
                milestoneBanner += "  |  ";
            }
            milestoneBanner += s"NEW CONTACT DM FROM \(newContactName)!";
        }

        // Check @V_Watch3r stalker escalation & creepy photo comments
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(game);
        if IsDefined(stalker) {
            let stalkerBanner = stalker.EvaluateProgression(this.m_subscribers, this);
            if StrLen(stalkerBanner) > 0 {
                if StrLen(milestoneBanner) > 0 {
                    milestoneBanner += "  |  ";
                }
                milestoneBanner += stalkerBanner;
            }
            let stalkerComment: PostComment;
            if stalker.MaybeGenerateStalkerComment(stalkerComment) {
                ArrayInsert(comments, 0, stalkerComment);
            }
        }

        this.m_lastMilestoneBanner = milestoneBanner;

        let post: UploadedPost;
        post.id = this.m_nextPostId;
        post.photoTitle = shot.displayTitle;
        post.caption = shot.caption;
        post.likes = likes;
        post.earnings = postEarnings;
        post.comments = comments;
        post.screenshotPathHash = shot.pathHash;
        post.isRealPhoto = true;
        post.isNSFW = shot.isNSFW;

        if fulfilledWhaleNow {
            ArrayPush(this.m_completedWhaleReqIds, whaleReq.requestId);
            ArrayPush(this.m_completedWhaleReqRanks, rankBefore.tier);
            ArrayPush(this.m_completedWhaleReqPayouts, fulfilledWhaleCash);
            ArrayPush(this.m_completedWhaleReqPostIds, post.id);
        }

        if shot.pathHash != 0u && isOriginal {
            this.EnsureUploadedStatsAligned();
            let hashIdx = ArrayFindFirst(this.m_uploadedHashes, shot.pathHash);
            if hashIdx >= 0 {
                this.m_uploadedPostIds[hashIdx] = post.id;
                this.m_uploadedLikes[hashIdx] = post.likes;
                this.m_uploadedEarnings[hashIdx] = post.earnings;
                this.m_uploadedSubs[hashIdx] = newSubs;
                this.m_uploadedVibeIds[hashIdx] = shot.vibeIndex;
                this.m_uploadedBrightness[hashIdx] = Clamp(shot.brightnessLevel, 0, 3);
                this.m_uploadedNsfwFlags[hashIdx] = shot.isNSFW ? 1 : 0;
            }
        }

        this.m_nextPostId += 1;
        this.m_pendingEddies += (postEarnings + milestoneBonus);
        if postEarnings > this.m_bestPostEarnings {
            this.m_bestPostEarnings = postEarnings;
        }
        if likes > this.m_bestPostLikes {
            this.m_bestPostLikes = likes;
        }
        let feedTag = shot.isNSFW ? "[SPICY]" : "[FASHION]";
        this.PushActivity(s"Uploaded \(feedTag) '\(post.photoTitle)' (+€$\(postEarnings), +\(newSubs) subs)");

        // Keep newest posts at the top of the feed (cap at 20 for UI performance)
        ArrayInsert(this.m_posts, 0, post);
        if ArraySize(this.m_posts) > 20 {
            ArrayResize(this.m_posts, 20);
        }

        this.SyncProgressionFacts();
        return post;
    }

    public func ClaimPendingEddies() -> Int32 {
        if this.m_pendingEddies <= 0 {
            return 0;
        }

        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        if !IsDefined(player) {
            return 0;
        }

        let payout = this.m_pendingEddies;
        let ts = GameInstance.GetTransactionSystem(game);
        ts.GiveItem(player, MarketSystem.Money(), payout);

        this.m_totalEarned += payout;
        this.m_pendingEddies = 0;
        this.PushActivity(s"Cashed out €$\(payout) to V's wallet!");
        return payout;
    }

    private func GetStreetCred(player: ref<PlayerPuppet>) -> Int32 {
        if !IsDefined(player) {
            return 1;
        }
        let devData = PlayerDevelopmentSystem.GetData(player);
        if !IsDefined(devData) {
            return 1;
        }
        return devData.GetProficiencyLevel(gamedataProficiencyType.StreetCred);
    }
}
