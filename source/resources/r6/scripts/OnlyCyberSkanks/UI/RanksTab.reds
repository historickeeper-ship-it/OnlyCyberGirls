module OnlyCyberSkanks.UI

import OnlyCyberSkanks.Data.*
import OnlyCyberSkanks.Integrations.*

public class OCSRanksTabController extends inkLogicController {
    private let m_owner: wref<OnlyCyberSkanksPageController>;
    private let m_rootPanel: wref<inkVerticalPanel>;

    private let m_roadmapPage: Int32;
    private let m_roadmapPage1Bg: wref<inkRectangle>;
    private let m_roadmapPage2Bg: wref<inkRectangle>;
    private let m_rankProgressText: wref<inkText>;
    private let m_ranksBarFill: wref<inkRectangle>;
    private let m_leaderboardContainer: wref<inkVerticalPanel>;
    private let m_rankRoadmapContainer: wref<inkVerticalPanel>;
    private let m_ranksNAHeader: wref<inkText>;
    private let m_ranksNAText: wref<inkText>;
    private let m_ranksNASubText: wref<inkText>;

    public func Build(owner: ref<OnlyCyberSkanksPageController>, parent: ref<inkVerticalPanel>) -> ref<inkVerticalPanel> {
        this.m_owner = owner;
        this.m_roadmapPage = 0;

        let page = new inkVerticalPanel();
        page.SetName(n"RanksPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        page.SetVisible(false);
        page.AttachController(this);
        page.Reparent(parent);
        this.m_rootPanel = page;

        let rankProgressText = OCSUIFactory.CreateText("", 30, new HDRColor(1.0, 0.88, 0.35, 1.0));
        rankProgressText.SetWrapping(true, 1840.0);
        rankProgressText.Reparent(page);
        this.m_rankProgressText = rankProgressText;

        let ranksBarOuter = new inkCanvas();
        ranksBarOuter.SetSize(new Vector2(1840.0, 18.0));
        ranksBarOuter.Reparent(page);

        let ranksBarTrack = new inkRectangle();
        ranksBarTrack.SetAnchor(inkEAnchor.Fill);
        ranksBarTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        ranksBarTrack.Reparent(ranksBarOuter);

        let ranksBarFill = new inkRectangle();
        ranksBarFill.SetAnchor(inkEAnchor.TopLeft);
        ranksBarFill.SetSize(new Vector2(0.0, 18.0));
        ranksBarFill.SetTintColor(new HDRColor(0.95, 0.22, 0.62, 1.0));
        ranksBarFill.Reparent(ranksBarOuter);
        this.m_ranksBarFill = ranksBarFill;

        // Main 2-Column Glass Cards: Leaderboard (Left) + Paginated Roadmap (Right)
        let colsRow = new inkHorizontalPanel();
        colsRow.SetChildMargin(new inkMargin(0.0, 0.0, 24.0, 0.0));
        colsRow.Reparent(page);

        // LEFT CARD: Night City Leaderboard (730x620)
        let lbOuter = new inkCanvas();
        lbOuter.SetSize(new Vector2(730.0, 620.0));
        lbOuter.Reparent(colsRow);

        let lbBorder = new inkRectangle();
        lbBorder.SetAnchor(inkEAnchor.Fill);
        lbBorder.SetTintColor(new HDRColor(0.95, 0.78, 0.25, 0.70));
        lbBorder.Reparent(lbOuter);

        let lbInner = new inkCanvas();
        lbInner.SetAnchor(inkEAnchor.Fill);
        lbInner.SetMargin(new inkMargin(3.0, 3.0, 3.0, 3.0));
        lbInner.Reparent(lbOuter);

        let lbBg = new inkRectangle();
        lbBg.SetAnchor(inkEAnchor.Fill);
        lbBg.SetTintColor(new HDRColor(0.06, 0.04, 0.12, 0.96));
        lbBg.Reparent(lbInner);

        let leftCol = new inkVerticalPanel();
        leftCol.SetAnchor(inkEAnchor.Fill);
        leftCol.SetMargin(new inkMargin(20.0, 16.0, 20.0, 16.0));
        leftCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 10.0));
        leftCol.Reparent(lbInner);

        let lbHeader = OCSUIFactory.CreateText("NIGHT CITY LEADERBOARD", 34, new HDRColor(1.0, 0.88, 0.35, 1.0));
        lbHeader.Reparent(leftCol);

        let lbContainer = new inkVerticalPanel();
        lbContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 8.0));
        lbContainer.Reparent(leftCol);
        this.m_leaderboardContainer = lbContainer;

        // RIGHT CARD: Creator Ranks & Perks Roadmap (1086x620)
        let rmOuter = new inkCanvas();
        rmOuter.SetSize(new Vector2(1086.0, 620.0));
        rmOuter.Reparent(colsRow);

        let rmBorder = new inkRectangle();
        rmBorder.SetAnchor(inkEAnchor.Fill);
        rmBorder.SetTintColor(new HDRColor(0.35, 0.85, 0.96, 0.80));
        rmBorder.Reparent(rmOuter);

        let rmInner = new inkCanvas();
        rmInner.SetAnchor(inkEAnchor.Fill);
        rmInner.SetMargin(new inkMargin(3.0, 3.0, 3.0, 3.0));
        rmInner.Reparent(rmOuter);

        let rmBg = new inkRectangle();
        rmBg.SetAnchor(inkEAnchor.Fill);
        rmBg.SetTintColor(new HDRColor(0.06, 0.04, 0.12, 0.96));
        rmBg.Reparent(rmInner);

        let rightCol = new inkVerticalPanel();
        rightCol.SetAnchor(inkEAnchor.Fill);
        rightCol.SetMargin(new inkMargin(22.0, 14.0, 22.0, 14.0));
        rightCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        rightCol.Reparent(rmInner);

        // Roadmap Header + Page Toggle Buttons (TIERS 1-5 / TIERS 6-10)
        let rmHeaderRow = new inkHorizontalPanel();
        rmHeaderRow.SetChildMargin(new inkMargin(0.0, 0.0, 16.0, 0.0));
        rmHeaderRow.Reparent(rightCol);

        let roadmapHeader = OCSUIFactory.CreateText("CREATOR RANKS & PERKS ROADMAP", 34, new HDRColor(0.40, 0.95, 1.0, 1.0));
        roadmapHeader.SetMargin(new inkMargin(0.0, 8.0, 24.0, 0.0));
        roadmapHeader.Reparent(rmHeaderRow);

        let p1Btn = OCSUIFactory.CreateTabButton(this, "TIERS 1-5", n"OnRoadmapPage1", 175.0);
        p1Btn.SetSize(new Vector2(175.0, 50.0));
        this.m_roadmapPage1Bg = p1Btn.GetWidget(n"Bg") as inkRectangle;
        p1Btn.Reparent(rmHeaderRow);

        let p2Btn = OCSUIFactory.CreateTabButton(this, "TIERS 6-10", n"OnRoadmapPage2", 185.0);
        p2Btn.SetSize(new Vector2(185.0, 50.0));
        this.m_roadmapPage2Bg = p2Btn.GetWidget(n"Bg") as inkRectangle;
        p2Btn.Reparent(rmHeaderRow);

        let roadmapContainer = new inkVerticalPanel();
        roadmapContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 10.0));
        roadmapContainer.Reparent(rightCol);
        this.m_rankRoadmapContainer = roadmapContainer;

        // BOTTOM FULL-WIDTH CARD: Negotiable Affection Rank Synergy (1840x126)
        let naOuter = new inkCanvas();
        naOuter.SetSize(new Vector2(1840.0, 126.0));
        naOuter.Reparent(page);

        let naBorder = new inkRectangle();
        naBorder.SetAnchor(inkEAnchor.Fill);
        naBorder.SetTintColor(new HDRColor(0.26, 0.88, 0.58, 0.75));
        naBorder.Reparent(naOuter);

        let naInner = new inkCanvas();
        naInner.SetAnchor(inkEAnchor.Fill);
        naInner.SetMargin(new inkMargin(3.0, 3.0, 3.0, 3.0));
        naInner.Reparent(naOuter);

        let naBg = new inkRectangle();
        naBg.SetAnchor(inkEAnchor.Fill);
        naBg.SetTintColor(new HDRColor(0.06, 0.04, 0.12, 0.96));
        naBg.Reparent(naInner);

        let naCol = new inkVerticalPanel();
        naCol.SetAnchor(inkEAnchor.Fill);
        naCol.SetMargin(new inkMargin(20.0, 12.0, 20.0, 12.0));
        naCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 6.0));
        naCol.Reparent(naInner);

        let naHeader = OCSUIFactory.CreateText("NEGOTIABLE AFFECTION RANK SYNERGY", 28, new HDRColor(0.30, 0.98, 0.65, 1.0));
        naHeader.Reparent(naCol);
        this.m_ranksNAHeader = naHeader;

        let naText = OCSUIFactory.CreateText("", 25, new HDRColor(0.96, 1.0, 0.98, 1.0));
        naText.Reparent(naCol);
        this.m_ranksNAText = naText;

        let naSubText = OCSUIFactory.CreateText("", 24, new HDRColor(0.84, 0.94, 1.0, 1.0));
        naSubText.Reparent(naCol);
        this.m_ranksNASubText = naSubText;

        return page;
    }

    public func SetVisible(vis: Bool) -> Void {
        if IsDefined(this.m_rootPanel) {
            this.m_rootPanel.SetVisible(vis);
        }
    }

    public func AutoSelectPageForRank(tier: Int32) -> Void {
        this.m_roadmapPage = (tier >= 6) ? 1 : 0;
    }

    protected cb func OnRoadmapPage1(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            this.m_roadmapPage = 0;
            this.m_owner.RefreshUI();
        }
        return true;
    }

    protected cb func OnRoadmapPage2(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            this.m_roadmapPage = 1;
            this.m_owner.RefreshUI();
        }
        return true;
    }

    public func Refresh(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if !IsDefined(this.m_owner) {
            return;
        }
        let game = this.m_owner.GetGame();
        let rank = sys.GetCurrentRank();
        let pos = sys.GetLeaderboardPosition();

        if IsDefined(this.m_rankProgressText) {
            let streak = sys.GetUploadStreak();
            let streakLabel = streak > 0 ? s"   |   Original Streak: \(streak)x (+\(sys.GetStreakBonusPct())%)" : "";
            if sys.HasNextRank() {
                let nextRank = sys.GetNextRank();
                this.m_rankProgressText.SetTintColor(new HDRColor(1.0, 0.88, 0.35, 1.0));
                this.m_rankProgressText.SetText(
                    s"Active Perks: \(rank.perkSummary)\(streakLabel)   |   Next: \(nextRank.title) (\(sys.GetSubscribers())/\(nextRank.minSubscribers) subs, \(sys.GetOriginalUploadCount())/\(nextRank.minOriginals) originals, +€$\(nextRank.milestoneReward))"
                );
                if IsDefined(this.m_ranksBarFill) {
                    let ratio = ClampF(Cast<Float>(sys.GetSubscribers()) / Cast<Float>(Max(1, nextRank.minSubscribers)), 0.0, 1.0);
                    this.m_ranksBarFill.SetSize(new Vector2(1840.0 * ratio, 18.0));
                }
            } else {
                this.m_rankProgressText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_rankProgressText.SetText(
                    s"MAX RANK — \(rank.perkSummary)\(streakLabel)   |   Night City's #1 Creator!"
                );
                if IsDefined(this.m_ranksBarFill) {
                    this.m_ranksBarFill.SetSize(new Vector2(1840.0, 18.0));
                }
            }
        }

        if IsDefined(this.m_leaderboardContainer) {
            this.m_leaderboardContainer.RemoveAllChildren();
            let entries = sys.GetLeaderboard();
            for entry in entries {
                let color = entry.isPlayer
                    ? new HDRColor(1.0, 0.28, 0.70, 1.0)
                    : new HDRColor(0.92, 0.94, 0.98, 1.0);
                if entry.isPlayer && entry.position == 1 {
                    color = new HDRColor(1.0, 0.88, 0.25, 1.0);
                }

                let prefix = entry.isPlayer ? ">> " : "   ";
                let deltaNote = (!entry.isPlayer && entry.recentDelta > 0) ? s" (+\(entry.recentDelta))" : "";
                let row = OCSUIFactory.CreateText(
                    s"\(prefix)#\(entry.position)  \(entry.handle)  —  \(entry.subscribers) subs\(deltaNote)  \(entry.rankBadge)",
                    25,
                    color
                );
                row.Reparent(this.m_leaderboardContainer);
            }
        }

        let naInstalled = NABridge.IsInstalled();
        if IsDefined(this.m_ranksNAHeader) {
            this.m_ranksNAHeader.SetVisible(true);
        }
        if IsDefined(this.m_ranksNAText) {
            if naInstalled {
                if NABridge.HasDollChipTier3Plus(game) {
                    let bedCredLv = NABridge.GetBedCredLevel(game);
                    let demandBonus = NABridge.GetClientDemandBonusPct(rank.tier);
                    let satBonus = NABridge.GetSatisfactionBonus(rank.tier);
                    this.m_ranksNAText.SetText(
                        s"BedCred Lv.\(bedCredLv)  |  Client Demand: +\(demandBonus)%  |  Satisfaction: +\(satBonus)"
                    );
                } else {
                    this.m_ranksNAText.SetText(
                        "NA BedCred Sync Locked (Install Tier 3+ DollChip) — Text Juli on your Holo-phone for your BedCred standing!"
                    );
                }
            } else {
                this.m_ranksNAText.SetText("Negotiable Affection mod not detected (optional synergy inactive).");
            }
        }
        if IsDefined(this.m_ranksNASubText) {
            if naInstalled {
                let womSubs = sys.GetWordOfMouthSubs();
                if sys.HasNextRank() {
                    let nextRank = sys.GetNextRank();
                    let nextPay = NABridge.GetPayoutBonusPct(nextRank.tier, pos);
                    let nextDemand = NABridge.GetClientDemandBonusPct(nextRank.tier);
                    let nextBC = NABridge.GetRankUpBedCredReward(nextRank.tier);
                    this.m_ranksNASubText.SetText(
                        s"Word-of-Mouth Shift Subs: +\(womSubs)  |  Next Rank NA Boost: +\(nextPay)% Pay, +\(nextDemand)% Demand, +\(nextBC) BedCred"
                    );
                } else {
                    this.m_ranksNASubText.SetText(
                        s"Word-of-Mouth Shift Subs: +\(womSubs)  |  #1 Celebrity Status Active across Night City!"
                    );
                }
            } else {
                this.m_ranksNASubText.SetText("Install Negotiable Affection to unlock Shift Pay, Client Demand & BedCred bonuses.");
            }
        }

        // Update Roadmap page toggle highlights
        let inactivePageTint = new HDRColor(0.18, 0.18, 0.28, 1.0);
        let activePageTint = new HDRColor(0.12, 0.44, 0.58, 1.0);
        if IsDefined(this.m_roadmapPage1Bg) {
            this.m_roadmapPage1Bg.SetTintColor(this.m_roadmapPage == 0 ? activePageTint : inactivePageTint);
        }
        if IsDefined(this.m_roadmapPage2Bg) {
            this.m_roadmapPage2Bg.SetTintColor(this.m_roadmapPage == 1 ? activePageTint : inactivePageTint);
        }

        if IsDefined(this.m_rankRoadmapContainer) {
            this.m_rankRoadmapContainer.RemoveAllChildren();
            let allRanks = CreatorProgression.GetAllRanks();
            let startIdx = (this.m_roadmapPage == 1) ? 5 : 0;
            let endIdx = Min(startIdx + 5, ArraySize(allRanks));
            let idx = startIdx;
            while idx < endIdx {
                let r = allRanks[idx];
                let stateTag = "[LOCKED]";
                let titleCol = new HDRColor(0.76, 0.78, 0.86, 1.0);
                let subCol = new HDRColor(0.62, 0.66, 0.76, 1.0);
                let borderCol = new HDRColor(0.28, 0.30, 0.44, 0.70);
                let fillCol = new HDRColor(0.05, 0.04, 0.10, 1.0);

                if r.tier == rank.tier {
                    stateTag = "[CURRENT]";
                    titleCol = new HDRColor(1.0, 0.88, 0.30, 1.0);
                    subCol = new HDRColor(0.98, 0.94, 0.78, 1.0);
                    borderCol = new HDRColor(1.0, 0.84, 0.25, 0.95);
                    fillCol = new HDRColor(0.14, 0.10, 0.04, 1.0);
                } else if r.tier < rank.tier {
                    stateTag = "[UNLOCKED]";
                    titleCol = new HDRColor(0.30, 0.98, 0.65, 1.0);
                    subCol = new HDRColor(0.76, 0.96, 0.88, 1.0);
                    borderCol = new HDRColor(0.22, 0.78, 0.52, 0.70);
                    fillCol = new HDRColor(0.04, 0.10, 0.08, 1.0);
                }

                let cardOuter = new inkCanvas();
                cardOuter.SetSize(new Vector2(1036.0, 92.0));
                cardOuter.Reparent(this.m_rankRoadmapContainer);

                let cardBorder = new inkRectangle();
                cardBorder.SetAnchor(inkEAnchor.Fill);
                cardBorder.SetTintColor(borderCol);
                cardBorder.Reparent(cardOuter);

                let cardInner = new inkCanvas();
                cardInner.SetAnchor(inkEAnchor.Fill);
                cardInner.SetMargin(new inkMargin(2.0, 2.0, 2.0, 2.0));
                cardInner.Reparent(cardOuter);

                let cardBg = new inkRectangle();
                cardBg.SetAnchor(inkEAnchor.Fill);
                cardBg.SetTintColor(fillCol);
                cardBg.Reparent(cardInner);

                let cardCol = new inkVerticalPanel();
                cardCol.SetAnchor(inkEAnchor.Fill);
                cardCol.SetMargin(new inkMargin(16.0, 10.0, 16.0, 8.0));
                cardCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 4.0));
                cardCol.Reparent(cardInner);

                let milestoneStr = r.milestoneReward > 0 ? s"   |   Milestone: +€$\(r.milestoneReward)" : "";
                let line1 = OCSUIFactory.CreateText(
                    s"\(stateTag)  R\(r.tier): \(r.title)   —   \(r.payoutMultiplierPct)% Payout\(milestoneStr)",
                    26,
                    titleCol
                );
                line1.Reparent(cardCol);

                let reqStr = r.tier == 1
                    ? "Req: Starting Rank"
                    : s"Req: \(r.minSubscribers) Subs, \(r.minOriginals) Originals";
                let detailStr = "";
                if naInstalled && r.tier >= 2 {
                    let naPay = NABridge.GetPayoutBonusPct(r.tier, 2);
                    let naDemand = NABridge.GetClientDemandBonusPct(r.tier);
                    let naBC = NABridge.GetRankUpBedCredReward(r.tier);
                    detailStr = s"NA: +\(naPay)% Pay, +\(naDemand)% Demand, +\(naBC) BC";
                } else {
                    detailStr = r.perkSummary;
                }

                let line2 = OCSUIFactory.CreateText(
                    s"\(reqStr)   |   \(detailStr)",
                    22,
                    subCol
                );
                line2.Reparent(cardCol);

                idx += 1;
            }
        }
    }
}
