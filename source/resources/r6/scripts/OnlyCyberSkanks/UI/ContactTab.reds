module OnlyCyberSkanks.UI

import OnlyCyberSkanks.Data.*
import OnlyCyberSkanks.Integrations.*

public class OCSContactTabController extends inkLogicController {
    private let m_owner: wref<OnlyCyberSkanksPageController>;
    private let m_rootPanel: wref<inkVerticalPanel>;

    private let m_contactIndex: Int32;

    private let m_contactConditionsText: wref<inkText>;
    private let m_contactBookedText: wref<inkText>;
    private let m_contactRepinBtn: wref<inkCanvas>;
    private let m_contactCancelBtn: wref<inkCanvas>;
    private let m_contactFromText: wref<inkText>;
    private let m_contactMsgText: wref<inkText>;
    private let m_contactReqText: wref<inkText>;
    private let m_contactRewardText: wref<inkText>;
    private let m_contactStatusText: wref<inkText>;
    private let m_contactInboxContainer: wref<inkVerticalPanel>;
    private let m_contactLoyalContainer: wref<inkVerticalPanel>;

    public func Build(owner: ref<OnlyCyberSkanksPageController>, parent: ref<inkVerticalPanel>) -> ref<inkVerticalPanel> {
        this.m_owner = owner;
        this.m_contactIndex = 0;

        let page = new inkVerticalPanel();
        page.SetName(n"ContactPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 18.0));
        page.SetVisible(false);
        page.AttachController(this);
        page.Reparent(parent);
        this.m_rootPanel = page;

        let condText = OCSUIFactory.CreateText("", 30, new HDRColor(0.40, 0.95, 1.0, 1.0));
        condText.Reparent(page);
        this.m_contactConditionsText = condText;

        // Active booked meetup banner + Re-pin & Cancel buttons
        let bookedRow = new inkHorizontalPanel();
        bookedRow.SetChildMargin(new inkMargin(0.0, 0.0, 24.0, 0.0));
        bookedRow.Reparent(page);

        let bookedText = OCSUIFactory.CreateText("", 30, new HDRColor(1.0, 0.88, 0.30, 1.0));
        bookedText.SetVisible(false);
        bookedText.Reparent(bookedRow);
        this.m_contactBookedText = bookedText;

        let repinBtn = OCSUIFactory.CreateButton(this, "RE-PIN GPS", n"OnRepinMeetupGPS", new HDRColor(0.12, 0.36, 0.56, 1.0), 220.0);
        repinBtn.SetVisible(false);
        repinBtn.Reparent(bookedRow);
        this.m_contactRepinBtn = repinBtn;

        let cancelBtn = OCSUIFactory.CreateButton(this, "CANCEL MEETUP", n"OnCancelMeetup", new HDRColor(0.48, 0.12, 0.14, 1.0), 270.0);
        cancelBtn.SetVisible(false);
        cancelBtn.Reparent(bookedRow);
        this.m_contactCancelBtn = cancelBtn;

        // Two-column Contact layout: Selected DM (Left) + Inbox List (Right)
        let colsRow = new inkHorizontalPanel();
        colsRow.SetChildMargin(new inkMargin(0.0, 0.0, 64.0, 0.0));
        colsRow.Reparent(page);

        let leftCol = new inkVerticalPanel();
        leftCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 16.0));
        leftCol.Reparent(colsRow);

        let dmHeader = OCSUIFactory.CreateText("CONTACT ME  —  PRIVATE FAN REQUEST", 38, new HDRColor(1.0, 0.30, 0.68, 1.0));
        dmHeader.Reparent(leftCol);

        let fromText = OCSUIFactory.CreateText("", 36, new HDRColor(1.0, 0.88, 0.35, 1.0));
        fromText.Reparent(leftCol);
        this.m_contactFromText = fromText;

        let msgText = OCSUIFactory.CreateText("", 32, new HDRColor(1.0, 1.0, 1.0, 1.0));
        msgText.Reparent(leftCol);
        this.m_contactMsgText = msgText;

        let reqText = OCSUIFactory.CreateText("", 30, new HDRColor(0.30, 0.98, 0.65, 1.0));
        reqText.Reparent(leftCol);
        this.m_contactReqText = reqText;

        let rewardText = OCSUIFactory.CreateText("", 32, new HDRColor(0.40, 0.95, 1.0, 1.0));
        rewardText.Reparent(leftCol);
        this.m_contactRewardText = rewardText;

        let btnRow = new inkHorizontalPanel();
        btnRow.SetChildMargin(new inkMargin(0.0, 0.0, 16.0, 0.0));
        btnRow.Reparent(leftCol);

        let prevDmBtn = OCSUIFactory.CreateButton(this, "< Prev DM", n"OnPrevContact", new HDRColor(0.22, 0.22, 0.34, 1.0), 210.0);
        prevDmBtn.Reparent(btnRow);

        let nextDmBtn = OCSUIFactory.CreateButton(this, "Next DM >", n"OnNextContact", new HDRColor(0.22, 0.22, 0.34, 1.0), 210.0);
        nextDmBtn.Reparent(btnRow);

        let declineDmBtn = OCSUIFactory.CreateButton(this, "DECLINE DM", n"OnDeclineContact", new HDRColor(0.42, 0.14, 0.18, 1.0), 230.0);
        declineDmBtn.Reparent(btnRow);

        let acceptBtn = OCSUIFactory.CreateButton(this, "ACCEPT MEETUP", n"OnAcceptMeetup", new HDRColor(0.06, 0.46, 0.30, 1.0), 320.0);
        acceptBtn.Reparent(leftCol);

        let contactStatus = OCSUIFactory.CreateText(
            "Accept a fan's DM to pin a meetup spot in your area — travel there wearing your Joytoy outfit to start the meet!",
            30,
            new HDRColor(0.92, 0.94, 1.0, 1.0)
        );
        contactStatus.Reparent(page);
        this.m_contactStatusText = contactStatus;

        // Right Column: Inbox List
        let rightCol = new inkVerticalPanel();
        rightCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        rightCol.Reparent(colsRow);

        let inboxHeader = OCSUIFactory.CreateText("INCOMING MEETUP REQUESTS", 38, new HDRColor(1.0, 0.88, 0.35, 1.0));
        inboxHeader.Reparent(rightCol);

        let inboxContainer = new inkVerticalPanel();
        inboxContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        inboxContainer.Reparent(rightCol);
        this.m_contactInboxContainer = inboxContainer;

        let loyalHeader = OCSUIFactory.CreateText("LOYAL NEGOTIABLE AFFECTION CLIENTS", 34, new HDRColor(0.30, 0.98, 0.65, 1.0));
        loyalHeader.SetMargin(new inkMargin(0.0, 18.0, 0.0, 0.0));
        loyalHeader.Reparent(rightCol);

        let loyalContainer = new inkVerticalPanel();
        loyalContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 8.0));
        loyalContainer.Reparent(rightCol);
        this.m_contactLoyalContainer = loyalContainer;

        return page;
    }

    public func SetVisible(vis: Bool) -> Void {
        if IsDefined(this.m_rootPanel) {
            this.m_rootPanel.SetVisible(vis);
        }
    }

    protected cb func OnPrevContact(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if IsDefined(sys) {
                let offers = sys.GetUnlockedOffers();
                let count = ArraySize(offers);
                if count > 0 {
                    this.m_contactIndex = (this.m_contactIndex - 1 + count) % count;
                    this.m_owner.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnNextContact(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if IsDefined(sys) {
                let offers = sys.GetUnlockedOffers();
                let count = ArraySize(offers);
                if count > 0 {
                    this.m_contactIndex = (this.m_contactIndex + 1) % count;
                    this.m_owner.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnDeclineContact(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if IsDefined(sys) {
                let offers = sys.GetUnlockedOffers();
                if this.m_contactIndex >= 0 && this.m_contactIndex < ArraySize(offers) {
                    let declined = offers[this.m_contactIndex];
                    sys.RemoveUnlockedOffer(declined.id);
                    this.m_contactIndex = 0;
                    if IsDefined(this.m_contactStatusText) {
                        this.m_contactStatusText.SetTintColor(new HDRColor(0.90, 0.92, 0.98, 1.0));
                        this.m_contactStatusText.SetText(s"Declined meetup request from \(declined.npcName).");
                    }
                    this.m_owner.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnAcceptMeetup(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let game = this.m_owner.GetGame();
            let sys = OnlyCyberSkanksSystem.GetInstance(game);
            if !IsDefined(sys) {
                return true;
            }

            let offers = sys.GetUnlockedOffers();
            if ArraySize(offers) == 0 {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.60, 0.25, 1.0));
                    this.m_contactStatusText.SetText("No fan meetup DMs yet! Upload photos to grow your subscribers.");
                }
                return true;
            }

            if !NABridge.IsInstalled() {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.45, 0.35, 1.0));
                    this.m_contactStatusText.SetText("Negotiable Affection mod is required to start in-person meetups.");
                }
                return true;
            }

            if this.m_contactIndex < 0 || this.m_contactIndex >= ArraySize(offers) {
                this.m_contactIndex = 0;
            }
            let offer = offers[this.m_contactIndex];
            let rank = sys.GetCurrentRank();
            let bedCred = NABridge.GetBedCredLevel(game);

            if rank.tier < offer.minRankTier {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.55, 0.25, 1.0));
                    this.m_contactStatusText.SetText(s"Locked: \(offer.npcName) requires Only CyberSkanks Rank \(offer.minRankTier)+ (you are Rank \(rank.tier)).");
                }
                return true;
            }

            if bedCred < offer.minBedCred {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.55, 0.25, 1.0));
                    this.m_contactStatusText.SetText(s"Locked: \(offer.npcName) requires BedCred Lv.\(offer.minBedCred)+ (you are Lv.\(bedCred)).");
                }
                return true;
            }

            if NABridge.IsLockedOut(game) {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.40, 0.35, 1.0));
                    this.m_contactStatusText.SetText("You are currently on Negotiable Affection lockout. Wait for lockout to clear first.");
                }
                return true;
            }

            if NABridge.IsMeetActive(game) {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.55, 0.25, 1.0));
                    this.m_contactStatusText.SetText("A Negotiable Affection shift is already active. Finish it before booking another.");
                }
                return true;
            }

            let pcInfo = "";
            if !NABridge.CanBookFromCurrentPC(game, pcInfo) {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.45, 0.35, 1.0));
                    this.m_contactStatusText.SetText(pcInfo);
                }
                return true;
            }

            let failReason = "";
            let booked = NABridge.BookMeetup(game, offer, failReason);

            if IsDefined(this.m_contactStatusText) {
                if booked {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.m_contactStatusText.SetText(
                        s"WAYPOINT & JOURNAL SET: \(NABridge.GetBookedMeetupSummary(game))"
                    );
                } else {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.95, 0.45, 0.35, 1.0));
                    let errMsg = StrLen(failReason) > 0 ? failReason : "Could not book meetup right now — try again in a moment.";
                    this.m_contactStatusText.SetText(errMsg);
                }
            }

            this.m_owner.RefreshUI();
        }
        return true;
    }

    protected cb func OnRepinMeetupGPS(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            if NABridge.RepinMeetupGPS(this.m_owner.GetGame()) {
                if IsDefined(this.m_contactStatusText) {
                    this.m_contactStatusText.SetTintColor(new HDRColor(0.40, 0.95, 1.0, 1.0));
                    this.m_contactStatusText.SetText("GPS waypoint re-pinned to your booked meetup spot!");
                }
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnCancelMeetup(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            NABridge.CancelMeetup(this.m_owner.GetGame());
            if IsDefined(this.m_contactStatusText) {
                this.m_contactStatusText.SetTintColor(new HDRColor(0.92, 0.94, 1.0, 1.0));
                this.m_contactStatusText.SetText("Booked meetup cancelled and map pin cleared.");
            }
            this.m_owner.RefreshUI();
        }
        return true;
    }

    public func Refresh(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if !IsDefined(this.m_owner) {
            return;
        }
        let game = this.m_owner.GetGame();
        let naInstalled = NABridge.IsInstalled();
        let outfitReady = naInstalled && NABridge.CheckOutfitReady(game);
        let lockedOut = naInstalled && NABridge.IsLockedOut(game);
        let meetActive = naInstalled && NABridge.IsMeetActive(game);
        let rank = sys.GetCurrentRank();
        let bedCred = NABridge.GetBedCredLevel(game);

        if IsDefined(this.m_contactConditionsText) {
            let naTag = naInstalled ? "[OK]" : "[NOT INSTALLED]";
            let outfitTag = outfitReady ? "[OK]" : "[EQUIP JOYTOY OUTFIT]";
            let lockTag = lockedOut ? "[LOCKED OUT]" : "[CLEAR]";
            let shiftTag = meetActive ? "[SHIFT ACTIVE]" : "[READY]";
            let slsTag = StreetBridge.IsInstalled() ? "  |  Streets: [SLS]" : "";
            let pcInfo = "";
            let pcOk = naInstalled && NABridge.CanBookFromCurrentPC(game, pcInfo);
            let aptTag = naInstalled ? (pcOk ? s"  |  Apartment: [\(pcInfo)]" : "  |  Apartment: [UNSUPPORTED]") : "";
            this.m_contactConditionsText.SetText(
                s"Meetup Conditions — NA: \(naTag)  |  Outfit: \(outfitTag)  |  Lockout: \(lockTag)  |  Status: \(shiftTag)\(slsTag)\(aptTag)"
            );
        }

        let hasBooked = NABridge.HasBookedMeetup(game);
        if IsDefined(this.m_contactBookedText) {
            this.m_contactBookedText.SetVisible(hasBooked);
            if hasBooked {
                this.m_contactBookedText.SetText(s"BOOKED: \(NABridge.GetBookedMeetupSummary(game))");
            }
        }
        if IsDefined(this.m_contactRepinBtn) {
            this.m_contactRepinBtn.SetVisible(hasBooked);
        }
        if IsDefined(this.m_contactCancelBtn) {
            this.m_contactCancelBtn.SetVisible(hasBooked);
        }

        if IsDefined(this.m_contactLoyalContainer) {
            this.m_contactLoyalContainer.RemoveAllChildren();
            if naInstalled {
                if NABridge.HasDollChipTier3Plus(game) {
                    let loyalLines = NABridge.GetTopLoyalClientLines(game, 5);
                    if ArraySize(loyalLines) == 0 {
                        let none = OCSUIFactory.CreateText("No Negotiable Affection client history yet — complete shifts to build loyal fans!", 26, new HDRColor(0.75, 0.78, 0.88, 1.0));
                        none.Reparent(this.m_contactLoyalContainer);
                    } else {
                        for l in loyalLines {
                            let row = OCSUIFactory.CreateText(s"> \(l)", 26, new HDRColor(0.86, 0.96, 0.92, 1.0));
                            row.Reparent(this.m_contactLoyalContainer);
                        }
                    }
                } else {
                    let locked = OCSUIFactory.CreateText("Tier 3+ DollChip required to sync loyal patrons here.", 26, new HDRColor(1.0, 0.78, 0.30, 1.0));
                    locked.Reparent(this.m_contactLoyalContainer);
                    let juliTip = OCSUIFactory.CreateText("Contact Juli on your Holo-phone (T -> Messages -> Juli) for your patron report!", 24, new HDRColor(0.75, 0.82, 0.94, 1.0));
                    juliTip.SetWrapping(true, 740.0);
                    juliTip.Reparent(this.m_contactLoyalContainer);
                }
            } else {
                let naOff = OCSUIFactory.CreateText("Install Negotiable Affection to unlock in-person VIP meetups.", 26, new HDRColor(0.75, 0.78, 0.88, 1.0));
                naOff.Reparent(this.m_contactLoyalContainer);
            }
        }

        let offers = sys.GetUnlockedOffers();
        let count = ArraySize(offers);
        if count == 0 {
            if IsDefined(this.m_contactFromText) {
                this.m_contactFromText.SetText("Inbox Empty — No Fan Requests Yet");
            }
            if IsDefined(this.m_contactMsgText) {
                this.m_contactMsgText.SetText(
                    s"Upload photos to grow your subscribers! Fans will start DMing you as your sub count climbs (next DM around \(sys.GetNextContactSubGoal()) subs)."
                );
            }
            if IsDefined(this.m_contactReqText) {
                this.m_contactReqText.SetText("");
            }
            if IsDefined(this.m_contactRewardText) {
                this.m_contactRewardText.SetText("");
            }
            if IsDefined(this.m_contactInboxContainer) {
                this.m_contactInboxContainer.RemoveAllChildren();
                let emptyRow = OCSUIFactory.CreateText("Waiting for fans to reach out...", 30, new HDRColor(0.75, 0.78, 0.88, 1.0));
                emptyRow.Reparent(this.m_contactInboxContainer);
            }
            return;
        }
        if this.m_contactIndex < 0 || this.m_contactIndex >= count {
            this.m_contactIndex = 0;
        }

        let offer = offers[this.m_contactIndex];
        let resSubd: Int32 = offer.subd;
        let resClientID: Int32 = offer.clientID;
        let resNpcName: String = offer.npcName;
        NABridge.ResolveAreaClientForOffer(game, offer, 0, resSubd, resClientID, resNpcName);
        let loyalty = NABridge.GetClientLoyaltyNote(game, resSubd, resClientID);
        let repeatCount = sys.GetOfferMeetupCount(offer.id);
        let repeatPct = sys.GetRepeatVipBonusPct(offer.id);
        let repeatBadge = repeatCount > 0 ? s"  [REPEAT VIP x\(repeatCount) +\(repeatPct)%]" : "";
        let qualified = naInstalled && rank.tier >= offer.minRankTier && bedCred >= offer.minBedCred;

        if IsDefined(this.m_contactFromText) {
            this.m_contactFromText.SetText(
                s"FROM: \(resNpcName) [\(offer.clientTier)]  \(loyalty)\(repeatBadge)"
            );
        }
        if IsDefined(this.m_contactMsgText) {
            this.m_contactMsgText.SetText(s"\"\(offer.message)\"");
        }
        if IsDefined(this.m_contactReqText) {
            let qTag = qualified ? "[QUALIFIED]" : "[LOCKED]";
            this.m_contactReqText.SetTintColor(qualified ? new HDRColor(0.30, 0.98, 0.65, 1.0) : new HDRColor(0.95, 0.55, 0.25, 1.0));
            this.m_contactReqText.SetText(
                s"Requires: Rank \(offer.minRankTier)+ & BedCred Lv.\(offer.minBedCred)+  —  \(qTag)"
            );
        }
        if IsDefined(this.m_contactRewardText) {
            this.m_contactRewardText.SetText(
                s"VIP Meetup Bonus: +€$\(offer.vipBonusEddies)  |  +\(offer.bonusSubs) Bonus Subs (on good shift)"
            );
        }

        if IsDefined(this.m_contactInboxContainer) {
            this.m_contactInboxContainer.RemoveAllChildren();
            let i: Int32 = 0;
            while i < count {
                let item = offers[i];
                let itemSubd: Int32 = item.subd;
                let itemClientID: Int32 = item.clientID;
                let itemNpcName: String = item.npcName;
                NABridge.ResolveAreaClientForOffer(game, item, 0, itemSubd, itemClientID, itemNpcName);
                let isSel = (i == this.m_contactIndex);
                let itemQual = naInstalled && rank.tier >= item.minRankTier && bedCred >= item.minBedCred;
                let prefix = isSel ? ">> " : "   ";
                let itemRep = sys.GetOfferMeetupCount(item.id);
                let repTag = itemRep > 0 ? s" [VIP x\(itemRep)]" : "";
                let tag = itemQual ? "[READY]" : s"[R\(item.minRankTier)/BC\(item.minBedCred)]";
                let col = isSel
                    ? new HDRColor(1.0, 0.88, 0.30, 1.0)
                    : (itemQual ? new HDRColor(0.90, 0.96, 1.0, 1.0) : new HDRColor(0.68, 0.70, 0.78, 1.0));

                let row = OCSUIFactory.CreateText(
                    s"\(prefix)\(itemNpcName) [\(item.clientTier)]\(repTag) — +€$\(item.vipBonusEddies) \(tag)",
                    30,
                    col
                );
                row.Reparent(this.m_contactInboxContainer);
                i += 1;
            }
        }
    }
}
