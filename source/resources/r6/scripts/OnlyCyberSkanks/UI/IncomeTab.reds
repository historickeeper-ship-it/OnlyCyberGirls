module OnlyCyberSkanks.UI

import OnlyCyberSkanks.Data.*
import OnlyCyberSkanks.Integrations.*

public class OCSIncomeTabController extends inkLogicController {
    private let m_owner: wref<OnlyCyberSkanksPageController>;
    private let m_rootPanel: wref<inkVerticalPanel>;

    private let m_incomePendingText: wref<inkText>;
    private let m_incomeStatusText: wref<inkText>;
    private let m_incomeOCSContainer: wref<inkVerticalPanel>;
    private let m_incomeNAContainer: wref<inkVerticalPanel>;
    private let m_incomeRankBarLabel: wref<inkText>;
    private let m_incomeRankBarFill: wref<inkRectangle>;
    private let m_incomeBCBarLabel: wref<inkText>;
    private let m_incomeBCBarOuter: wref<inkCanvas>;
    private let m_incomeBCBarFill: wref<inkRectangle>;

    public func Build(owner: ref<OnlyCyberSkanksPageController>, parent: ref<inkVerticalPanel>) -> ref<inkVerticalPanel> {
        this.m_owner = owner;

        let page = new inkVerticalPanel();
        page.SetName(n"IncomePage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 22.0));
        page.SetVisible(false);
        page.AttachController(this);
        page.Reparent(parent);
        this.m_rootPanel = page;

        let payoutRow = new inkHorizontalPanel();
        payoutRow.SetChildMargin(new inkMargin(0.0, 0.0, 36.0, 0.0));
        payoutRow.Reparent(page);

        let pendingText = OCSUIFactory.CreateText("PENDING PAYOUT: €$0", 44, new HDRColor(0.30, 0.98, 0.65, 1.0));
        pendingText.Reparent(payoutRow);
        this.m_incomePendingText = pendingText;

        let claimBtn = OCSUIFactory.CreateButton(this, "CLAIM EDDIES", n"OnClaimEddies", new HDRColor(0.06, 0.46, 0.30, 1.0), 340.0);
        claimBtn.Reparent(payoutRow);

        let incomeStatus = OCSUIFactory.CreateText("Cash out your Only CyberSkanks earnings anytime.", 30, new HDRColor(0.90, 0.92, 0.98, 1.0));
        incomeStatus.Reparent(page);
        this.m_incomeStatusText = incomeStatus;

        let colsRow = new inkHorizontalPanel();
        colsRow.SetChildMargin(new inkMargin(0.0, 0.0, 80.0, 0.0));
        colsRow.Reparent(page);

        let ocsCol = new inkVerticalPanel();
        ocsCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        ocsCol.Reparent(colsRow);

        let ocsHeader = OCSUIFactory.CreateText("ONLY CYBERSKANKS INCOME", 40, new HDRColor(1.0, 0.30, 0.68, 1.0));
        ocsHeader.Reparent(ocsCol);

        let ocsContainer = new inkVerticalPanel();
        ocsContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        ocsContainer.Reparent(ocsCol);
        this.m_incomeOCSContainer = ocsContainer;

        let naCol = new inkVerticalPanel();
        naCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        naCol.Reparent(colsRow);

        let naHeader = OCSUIFactory.CreateText("NEGOTIABLE AFFECTION INCOME", 40, new HDRColor(0.30, 0.98, 0.65, 1.0));
        naHeader.Reparent(naCol);

        let naContainer = new inkVerticalPanel();
        naContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        naContainer.Reparent(naCol);
        this.m_incomeNAContainer = naContainer;

        // Visual Progress Bars for Next Rank & Next BedCred Level
        let incRankLabel = OCSUIFactory.CreateText("", 28, new HDRColor(1.0, 0.88, 0.35, 1.0));
        incRankLabel.SetMargin(new inkMargin(0.0, 14.0, 0.0, 0.0));
        incRankLabel.Reparent(page);
        this.m_incomeRankBarLabel = incRankLabel;

        let incRankOuter = new inkCanvas();
        incRankOuter.SetSize(new Vector2(1240.0, 22.0));
        incRankOuter.Reparent(page);

        let incRankTrack = new inkRectangle();
        incRankTrack.SetAnchor(inkEAnchor.Fill);
        incRankTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        incRankTrack.Reparent(incRankOuter);

        let incRankFill = new inkRectangle();
        incRankFill.SetAnchor(inkEAnchor.TopLeft);
        incRankFill.SetSize(new Vector2(0.0, 22.0));
        incRankFill.SetTintColor(new HDRColor(0.95, 0.22, 0.62, 1.0));
        incRankFill.Reparent(incRankOuter);
        this.m_incomeRankBarFill = incRankFill;

        let incBCLabel = OCSUIFactory.CreateText("", 26, new HDRColor(0.30, 0.98, 0.65, 1.0));
        incBCLabel.SetMargin(new inkMargin(0.0, 8.0, 0.0, 0.0));
        incBCLabel.SetVisible(false);
        incBCLabel.Reparent(page);
        this.m_incomeBCBarLabel = incBCLabel;

        let incBCOuter = new inkCanvas();
        incBCOuter.SetSize(new Vector2(1240.0, 22.0));
        incBCOuter.SetVisible(false);
        incBCOuter.Reparent(page);
        this.m_incomeBCBarOuter = incBCOuter;

        let incBCTrack = new inkRectangle();
        incBCTrack.SetAnchor(inkEAnchor.Fill);
        incBCTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        incBCTrack.Reparent(incBCOuter);

        let incBCFill = new inkRectangle();
        incBCFill.SetAnchor(inkEAnchor.TopLeft);
        incBCFill.SetSize(new Vector2(0.0, 22.0));
        incBCFill.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
        incBCFill.Reparent(incBCOuter);
        this.m_incomeBCBarFill = incBCFill;

        return page;
    }

    public func SetVisible(vis: Bool) -> Void {
        if IsDefined(this.m_rootPanel) {
            this.m_rootPanel.SetVisible(vis);
        }
    }

    protected cb func OnClaimEddies(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if IsDefined(sys) {
                let claimed = sys.ClaimPendingEddies();
                let msg = claimed > 0
                    ? s"Transferred €$\(claimed) to your account!"
                    : "No pending eddies to claim yet. Upload a photo first!";
                let col = claimed > 0
                    ? new HDRColor(0.30, 0.98, 0.65, 1.0)
                    : new HDRColor(0.90, 0.92, 0.98, 1.0);

                this.m_owner.SetUploadStatus(msg, col);
                if IsDefined(this.m_incomeStatusText) {
                    this.m_incomeStatusText.SetTintColor(col);
                    this.m_incomeStatusText.SetText(msg);
                }
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    private func AddIncomeLine(container: wref<inkVerticalPanel>, text: String, color: HDRColor) -> Void {
        let row = OCSUIFactory.CreateText(text, 32, color);
        row.Reparent(container);
    }

    public func Refresh(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if !IsDefined(this.m_owner) {
            return;
        }
        let game = this.m_owner.GetGame();
        let rank = sys.GetCurrentRank();
        let pending = sys.GetPendingEddies();
        let ocsLifetime = sys.GetTotalEarned();
        let totalUploads = sys.GetTotalUploadCount();
        let originals = sys.GetOriginalUploadCount();
        let avgPerUpload = totalUploads > 0 ? ((ocsLifetime + pending) / totalUploads) : 0;

        if IsDefined(this.m_incomePendingText) {
            this.m_incomePendingText.SetText(s"PENDING PAYOUT: €$\(pending)");
        }

        if IsDefined(this.m_incomeOCSContainer) {
            this.m_incomeOCSContainer.RemoveAllChildren();

            this.AddIncomeLine(this.m_incomeOCSContainer, s"Lifetime Cashed Out:   €$\(ocsLifetime)", new HDRColor(1.0, 1.0, 1.0, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Unclaimed Pending:     €$\(pending)", new HDRColor(0.30, 0.98, 0.65, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Total Uploads:         \(totalUploads)  (\(originals) Original Captures)", new HDRColor(0.90, 0.94, 1.0, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Avg Earned / Upload:   €$\(avgPerUpload)", new HDRColor(0.90, 0.94, 1.0, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Rank Payout Scale:     \(rank.payoutMultiplierPct)%  (\(rank.badge) \(rank.title))", new HDRColor(1.0, 0.88, 0.35, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Original Streak:       \(sys.GetUploadStreak())x  (+\(sys.GetStreakBonusPct())% Bonus)", new HDRColor(1.0, 0.88, 0.35, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Tip Chance Bonus:      +\(rank.tipChanceBonus)% from Rank", new HDRColor(0.40, 0.95, 1.0, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Rival Collabs Done:    \(sys.GetCompletedCollabsCount()) / 5", new HDRColor(1.0, 0.35, 0.78, 1.0));
            this.AddIncomeLine(this.m_incomeOCSContainer, s"Fashion / Spicy Drops: \(sys.GetSFWUploadCount()) Fashion / \(sys.GetNSFWUploadCount()) Spicy  (\(sys.GetCompletedWhaleRequestsCount()) Whale Requests)", new HDRColor(1.0, 0.88, 0.35, 1.0));
        }

        if IsDefined(this.m_incomeNAContainer) {
            this.m_incomeNAContainer.RemoveAllChildren();

            if NABridge.IsInstalled() {
                if NABridge.HasDollChipTier3Plus(game) {
                    let naEarnings = NABridge.GetTotalNAEarnings(game);
                    let combined: Int64 = Cast<Int64>(ocsLifetime + pending) + naEarnings;
                    let shifts = NABridge.GetTotalShifts(game);
                    let goodShifts = NABridge.GetGoodShifts(game);
                    let successPct = shifts > 0 ? ((goodShifts * 100) / shifts) : 0;
                    let bcLv = NABridge.GetBedCredLevel(game);
                    let bcProg = NABridge.GetBedCredProgress(game);
                    let bcThresh = NABridge.GetBedCredThreshold(game);
                    let naFameBonus = sys.GetNAFameBonusEarned();
                    let womSubs = sys.GetWordOfMouthSubs();
                    let hygienePct = NABridge.GetHygienePct(game);

                    this.AddIncomeLine(this.m_incomeNAContainer, s"Combined Hustle Total: €$\(combined)", new HDRColor(1.0, 0.88, 0.35, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"NA Shift Earnings:     €$\(naEarnings)", new HDRColor(1.0, 1.0, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"OCS Fame Bonus Paid:   €$\(naFameBonus)", new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"Shifts Worked:         \(shifts)  (\(goodShifts) Good — \(successPct)%)", new HDRColor(0.90, 0.94, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"BedCred Standing:      Lv.\(bcLv)  (\(bcProg)/\(bcThresh) BC)", new HDRColor(0.40, 0.95, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"Word-of-Mouth Subs:    +\(womSubs) subs from NA shifts", new HDRColor(1.0, 0.35, 0.72, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"VIP Meetups Done:      \(sys.GetCompletedMeetupsCount()) completed", new HDRColor(1.0, 0.88, 0.35, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"Hygiene Status:        \(hygienePct)%", new HDRColor(0.40, 0.95, 1.0, 1.0));

                    if IsDefined(this.m_incomeBCBarLabel) {
                        this.m_incomeBCBarLabel.SetVisible(true);
                        let bcPct = Cast<Int32>(ClampF(Cast<Float>(bcProg) / Cast<Float>(Max(1, bcThresh)), 0.0, 1.0) * 100.0);
                        this.m_incomeBCBarLabel.SetText(s"Negotiable Affection BedCred Progress — Lv.\(bcLv) (\(bcProg)/\(bcThresh) BC, \(bcPct)%)");
                    }
                    if IsDefined(this.m_incomeBCBarOuter) {
                        this.m_incomeBCBarOuter.SetVisible(true);
                    }
                    if IsDefined(this.m_incomeBCBarFill) {
                        let bcRatio = ClampF(Cast<Float>(bcProg) / Cast<Float>(Max(1, bcThresh)), 0.0, 1.0);
                        this.m_incomeBCBarFill.SetSize(new Vector2(1240.0 * bcRatio, 22.0));
                    }
                } else {
                    this.AddIncomeLine(this.m_incomeNAContainer, "NA Career & BedCred Sync:  [LOCKED — Tier 3+ DollChip Required]", new HDRColor(1.0, 0.78, 0.30, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, "Install a Tier 3+ (Rare or higher) DollChip cyberware to sync your", new HDRColor(0.90, 0.94, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, "Negotiable Affection BedCred, shifts, and career stats right here.", new HDRColor(0.90, 0.94, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, "Until then, contact Juli on your Holo-phone (T -> Messages -> Juli)", new HDRColor(0.40, 0.95, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, "for your BedCred level, body count, reviews, earnings & top patrons!", new HDRColor(0.40, 0.95, 1.0, 1.0));
                    this.AddIncomeLine(this.m_incomeNAContainer, s"VIP Meetups Done:      \(sys.GetCompletedMeetupsCount()) completed", new HDRColor(1.0, 0.88, 0.35, 1.0));

                    if IsDefined(this.m_incomeBCBarLabel) {
                        this.m_incomeBCBarLabel.SetVisible(false);
                    }
                    if IsDefined(this.m_incomeBCBarOuter) {
                        this.m_incomeBCBarOuter.SetVisible(false);
                    }
                }
            } else {
                this.AddIncomeLine(this.m_incomeNAContainer, "Negotiable Affection mod is not installed.", new HDRColor(0.80, 0.82, 0.90, 1.0));
                this.AddIncomeLine(this.m_incomeNAContainer, "Install Negotiable Affection to track combined shift income,", new HDRColor(0.75, 0.78, 0.88, 1.0));
                this.AddIncomeLine(this.m_incomeNAContainer, "BedCred progress, and Only CyberSkanks fame payouts here!", new HDRColor(0.75, 0.78, 0.88, 1.0));
                if IsDefined(this.m_incomeBCBarLabel) {
                    this.m_incomeBCBarLabel.SetVisible(false);
                }
                if IsDefined(this.m_incomeBCBarOuter) {
                    this.m_incomeBCBarOuter.SetVisible(false);
                }
            }
        }

        // Next Creator Rank progress bar on Income page
        if sys.HasNextRank() {
            let nextRank = sys.GetNextRank();
            let subs = sys.GetSubscribers();
            let ratio = ClampF(Cast<Float>(subs) / Cast<Float>(Max(1, nextRank.minSubscribers)), 0.0, 1.0);
            let pct = Cast<Int32>(ratio * 100.0);
            if IsDefined(this.m_incomeRankBarLabel) {
                this.m_incomeRankBarLabel.SetText(
                    s"Creator Rank Progress — Next: \(nextRank.title) (\(subs)/\(nextRank.minSubscribers) subs, \(pct)%, Reward: +€$\(nextRank.milestoneReward))"
                );
            }
            if IsDefined(this.m_incomeRankBarFill) {
                this.m_incomeRankBarFill.SetSize(new Vector2(1240.0 * ratio, 22.0));
            }
        } else {
            if IsDefined(this.m_incomeRankBarLabel) {
                this.m_incomeRankBarLabel.SetText(s"Creator Rank Progress — MAX RANK \(rank.badge) \(rank.title) (100%)");
            }
            if IsDefined(this.m_incomeRankBarFill) {
                this.m_incomeRankBarFill.SetSize(new Vector2(1240.0, 22.0));
            }
        }
    }
}
