module OnlyCyberSkanks.UI

import OnlyCyberSkanks.Data.*

public class OCSUploadTabController extends inkLogicController {
    private let m_owner: wref<OnlyCyberSkanksPageController>;
    private let m_rootPanel: wref<inkVerticalPanel>;

    private let m_uploadIndex: Int32;
    private let m_uploadIsNSFW: Bool;
    private let m_lastUploadPreviewHash: Uint32;
    private let m_hasLoadedUploadPreview: Bool;

    private let m_uploadPreviewImage: wref<inkImage>;
    private let m_uploadPreviewPlaceholder: wref<inkText>;
    private let m_uploadTitleText: wref<inkText>;
    private let m_uploadBadgeText: wref<inkText>;
    private let m_uploadCaptionText: wref<inkText>;
    private let m_uploadCollabText: wref<inkText>;
    private let m_uploadWhaleReqText: wref<inkText>;
    private let m_uploadFeedBtnBg: wref<inkRectangle>;
    private let m_uploadFeedBtnLabel: wref<inkText>;
    private let m_uploadBrightnessLabel: wref<inkText>;
    private let m_promoStatusText: wref<inkText>;
    private let m_statusText: wref<inkText>;

    public func Build(owner: ref<OnlyCyberSkanksPageController>, parent: ref<inkVerticalPanel>) -> ref<inkVerticalPanel> {
        this.m_owner = owner;
        this.m_uploadIndex = 0;
        this.m_uploadIsNSFW = false;
        this.m_lastUploadPreviewHash = 0u;
        this.m_hasLoadedUploadPreview = false;

        let page = new inkVerticalPanel();
        page.SetName(n"UploadPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 16.0));
        page.AttachController(this);
        page.Reparent(parent);
        this.m_rootPanel = page;

        let sectionHeader = OCSUIFactory.CreateText("UPLOAD NEW PHOTO  (ONLY UN-UPLOADED CAPTURES SHOWN)", 34, new HDRColor(1.0, 0.88, 0.35, 1.0));
        sectionHeader.Reparent(page);

        let collabBanner = OCSUIFactory.CreateText("", 26, new HDRColor(1.0, 0.35, 0.78, 1.0));
        collabBanner.SetWrapping(true, 1650.0);
        collabBanner.SetVisible(false);
        collabBanner.Reparent(page);
        this.m_uploadCollabText = collabBanner;

        let whaleReqBanner = OCSUIFactory.CreateText("", 25, new HDRColor(1.0, 0.85, 0.28, 1.0));
        whaleReqBanner.SetWrapping(true, 1650.0);
        whaleReqBanner.SetVisible(false);
        whaleReqBanner.Reparent(page);
        this.m_uploadWhaleReqText = whaleReqBanner;

        let browserRow = new inkHorizontalPanel();
        browserRow.SetChildMargin(new inkMargin(0.0, 0.0, 32.0, 0.0));
        browserRow.Reparent(page);

        // Left: Large 16:9 Live Preview of Unused Capture (960x540)
        let previewOuter = new inkCanvas();
        previewOuter.SetName(n"UploadPreviewFrame");
        previewOuter.SetSize(new Vector2(960.0, 540.0));
        previewOuter.Reparent(browserRow);

        let previewBorder = new inkRectangle();
        previewBorder.SetAnchor(inkEAnchor.Fill);
        previewBorder.SetTintColor(new HDRColor(0.95, 0.20, 0.58, 1.0));
        previewBorder.Reparent(previewOuter);

        let previewInner = new inkCanvas();
        previewInner.SetAnchor(inkEAnchor.Fill);
        previewInner.SetMargin(new inkMargin(6.0, 6.0, 6.0, 6.0));
        previewInner.Reparent(previewOuter);

        let previewBg = new inkRectangle();
        previewBg.SetAnchor(inkEAnchor.Fill);
        previewBg.SetTintColor(new HDRColor(0.05, 0.03, 0.09, 1.0));
        previewBg.Reparent(previewInner);

        let previewImg = new inkImage();
        previewImg.SetName(n"UploadPreviewImage");
        previewImg.SetAnchor(inkEAnchor.Fill);
        previewImg.SetFitToContent(false);
        previewImg.SetVisible(false);
        previewImg.Reparent(previewInner);
        this.m_uploadPreviewImage = previewImg;

        let placeholder = OCSUIFactory.CreateText("Scanning Pictures\\Cyberpunk 2077...", 32, new HDRColor(0.85, 0.85, 0.92, 1.0));
        placeholder.SetAnchor(inkEAnchor.Centered);
        placeholder.SetAnchorPoint(new Vector2(0.5, 0.5));
        placeholder.Reparent(previewInner);
        this.m_uploadPreviewPlaceholder = placeholder;

        // Right: Selected Unused Photo Details + Upload Controls
        let detailsCol = new inkVerticalPanel();
        detailsCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        detailsCol.Reparent(browserRow);

        // Fixed-height text slots so varying title/caption lengths never shift the buttons below
        let titleSlot = new inkCanvas();
        titleSlot.SetSize(new Vector2(810.0, 92.0));
        titleSlot.Reparent(detailsCol);

        let selectedTitle = OCSUIFactory.CreateText("Unused Photo Mode Captures", 34, new HDRColor(1.0, 0.88, 0.35, 1.0));
        selectedTitle.SetAnchor(inkEAnchor.TopLeft);
        selectedTitle.SetWrapping(true, 810.0);
        selectedTitle.Reparent(titleSlot);
        this.m_uploadTitleText = selectedTitle;

        let badgeSlot = new inkCanvas();
        badgeSlot.SetSize(new Vector2(810.0, 42.0));
        badgeSlot.Reparent(detailsCol);

        let selectedBadge = OCSUIFactory.CreateText("", 29, new HDRColor(0.30, 0.98, 0.65, 1.0));
        selectedBadge.SetAnchor(inkEAnchor.TopLeft);
        selectedBadge.SetWrapping(true, 810.0);
        selectedBadge.Reparent(badgeSlot);
        this.m_uploadBadgeText = selectedBadge;

        let captionSlot = new inkCanvas();
        captionSlot.SetSize(new Vector2(810.0, 88.0));
        captionSlot.Reparent(detailsCol);

        let selectedCaption = OCSUIFactory.CreateText("", 29, new HDRColor(1.0, 1.0, 1.0, 1.0));
        selectedCaption.SetAnchor(inkEAnchor.TopLeft);
        selectedCaption.SetWrapping(true, 810.0);
        selectedCaption.Reparent(captionSlot);
        this.m_uploadCaptionText = selectedCaption;

        let navRow = new inkHorizontalPanel();
        navRow.SetChildMargin(new inkMargin(0.0, 0.0, 12.0, 0.0));
        navRow.Reparent(detailsCol);

        let prevBtn = OCSUIFactory.CreateButton(this, "< Prev", n"OnPrevUpload", new HDRColor(0.22, 0.22, 0.34, 1.0), 170.0);
        prevBtn.Reparent(navRow);

        let nextBtn = OCSUIFactory.CreateButton(this, "Next >", n"OnNextUpload", new HDRColor(0.22, 0.22, 0.34, 1.0), 170.0);
        nextBtn.Reparent(navRow);

        let refreshBtn = OCSUIFactory.CreateButton(this, "Refresh", n"OnRefreshGallery", new HDRColor(0.14, 0.34, 0.50, 1.0), 180.0);
        refreshBtn.Reparent(navRow);

        let captionBtn = OCSUIFactory.CreateButton(this, "Vibe / Caption", n"OnRerollCaption", new HDRColor(0.32, 0.16, 0.50, 1.0), 235.0);
        captionBtn.Reparent(navRow);

        let actionsRow = new inkHorizontalPanel();
        actionsRow.SetChildMargin(new inkMargin(0.0, 0.0, 10.0, 0.0));
        actionsRow.Reparent(detailsCol);

        let uploadBtn = OCSUIFactory.CreateButton(this, "UPLOAD PHOTO", n"OnUploadPhoto", new HDRColor(0.62, 0.08, 0.36, 1.0), 235.0);
        uploadBtn.Reparent(actionsRow);

        let feedToggleBtn = OCSUIFactory.CreateTabButton(this, "FEED: FASHION", n"OnToggleUploadFeed", 215.0);
        this.m_uploadFeedBtnBg = feedToggleBtn.GetWidget(n"Bg") as inkRectangle;
        this.m_uploadFeedBtnLabel = feedToggleBtn.GetWidget(n"Label") as inkText;
        feedToggleBtn.Reparent(actionsRow);

        let viewGalleryBtn = OCSUIFactory.CreateButton(this, "GALLERY", n"OnGoToGallery", new HDRColor(0.16, 0.30, 0.48, 1.0), 155.0);
        viewGalleryBtn.Reparent(actionsRow);

        let uploadBrightBtn = OCSUIFactory.CreateButton(this, "BRIGHT: 100%", n"OnCycleUploadBrightness", new HDRColor(0.38, 0.28, 0.08, 1.0), 195.0);
        this.m_uploadBrightnessLabel = uploadBrightBtn.GetWidget(n"Label") as inkText;
        uploadBrightBtn.Reparent(actionsRow);

        // Promo Boosters Section
        let promoHeader = OCSUIFactory.CreateText("PROMO BOOSTERS  (INVEST EDDIES TO CLIMB)", 28, new HDRColor(1.0, 0.88, 0.35, 1.0));
        promoHeader.SetMargin(new inkMargin(0.0, 12.0, 0.0, 0.0));
        promoHeader.Reparent(detailsCol);

        let promoStatus = OCSUIFactory.CreateText("Active Boosters: None", 24, new HDRColor(0.84, 0.94, 1.0, 1.0));
        promoStatus.SetWrapping(true, 810.0);
        promoStatus.Reparent(detailsCol);
        this.m_promoStatusText = promoStatus;

        let promoRow = new inkHorizontalPanel();
        promoRow.SetChildMargin(new inkMargin(0.0, 0.0, 12.0, 0.0));
        promoRow.Reparent(detailsCol);

        let adBtn = OCSUIFactory.CreateButton(this, "AD (€$150)", n"OnBuyJigJigAd", new HDRColor(0.24, 0.16, 0.48, 1.0), 235.0);
        adBtn.Reparent(promoRow);

        let whaleBtn = OCSUIFactory.CreateButton(this, "WHALE (€$350)", n"OnBuyCorpoFeature", new HDRColor(0.46, 0.30, 0.06, 1.0), 260.0);
        whaleBtn.Reparent(promoRow);

        let viralBtn = OCSUIFactory.CreateButton(this, "VIRAL (€$750)", n"OnBuyViralPush", new HDRColor(0.08, 0.42, 0.32, 1.0), 260.0);
        viralBtn.Reparent(promoRow);

        let promoHint = OCSUIFactory.CreateText("+50% Subs Next Upload   |   Guaranteed Whale Tip   |   Viral Sub Burst Next Upload", 24, new HDRColor(0.76, 0.80, 0.90, 1.0));
        promoHint.SetWrapping(true, 810.0);
        promoHint.Reparent(detailsCol);

        let statusText = OCSUIFactory.CreateText("Pick an unused Photo Mode capture and click UPLOAD PHOTO. Uploaded shots move to your Gallery.", 30, new HDRColor(0.95, 0.95, 1.0, 1.0));
        statusText.SetWrapping(true, 1650.0);
        statusText.Reparent(page);
        this.m_statusText = statusText;

        return page;
    }

    public func SetVisible(vis: Bool) -> Void {
        if IsDefined(this.m_rootPanel) {
            this.m_rootPanel.SetVisible(vis);
        }
    }

    public func ResetPreviewCache() -> Void {
        this.m_hasLoadedUploadPreview = false;
        this.m_lastUploadPreviewHash = 0u;
    }

    public func ResetIndex() -> Void {
        this.m_uploadIndex = 0;
    }

    public func SetStatus(text: String, color: HDRColor) -> Void {
        if IsDefined(this.m_statusText) {
            this.m_statusText.SetTintColor(color);
            this.m_statusText.SetText(text);
        }
    }

    public func SetStatusTextOnly(text: String) -> Void {
        if IsDefined(this.m_statusText) {
            this.m_statusText.SetText(text);
        }
    }

    protected cb func OnPrevUpload(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let unused = this.m_owner.CollectUnusedShots(sys);
            let count = ArraySize(unused);
            if count > 0 {
                this.m_uploadIndex = (this.m_uploadIndex - 1 + count) % count;
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnNextUpload(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let unused = this.m_owner.CollectUnusedShots(sys);
            let count = ArraySize(unused);
            if count > 0 {
                this.m_uploadIndex = (this.m_uploadIndex + 1) % count;
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnRefreshGallery(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            this.m_owner.RequestGalleryRefresh();
        }
        return true;
    }

    protected cb func OnGoToGallery(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            this.m_owner.SwitchToTab(1);
        }
        return true;
    }

    protected cb func OnRerollCaption(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let unused = this.m_owner.CollectUnusedShots(sys);
            if this.m_uploadIndex >= 0 && this.m_uploadIndex < ArraySize(unused) {
                let shot = unused[this.m_uploadIndex];
                shot.isNSFW = this.m_uploadIsNSFW;
                shot.vibeIndex = (shot.vibeIndex + 1) % CommentPool.GetVibeCount();
                shot.caption = CommentPool.GetVibeCaptionForFeed(shot.vibeIndex, shot.isNSFW, this.m_uploadIndex + RandRange(1, 50));
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnToggleUploadFeed(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let activeReq: WhaleSpicyRequest;
            let hasSpicyReq = IsDefined(sys) && sys.GetActiveWhaleSpicyRequest(activeReq);
            if !this.m_uploadIsNSFW && !hasSpicyReq {
                this.SetStatus(
                    "SPICY Vault is locked — wait for a Corpo Whale Spicy Request DM before uploading a SPICY photo!",
                    new HDRColor(0.95, 0.60, 0.25, 1.0)
                );
                return true;
            }
            this.m_uploadIsNSFW = !this.m_uploadIsNSFW;
            let unused = this.m_owner.CollectUnusedShots(sys);
            if this.m_uploadIndex >= 0 && this.m_uploadIndex < ArraySize(unused) {
                let shot = unused[this.m_uploadIndex];
                shot.isNSFW = this.m_uploadIsNSFW;
                shot.caption = CommentPool.GetVibeCaptionForFeed(shot.vibeIndex, shot.isNSFW, shot.screenshotIndex + RandRange(1, 50));
            }
            this.m_owner.RefreshUI();
        }
        return true;
    }

    protected cb func OnCycleUploadBrightness(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let unused = this.m_owner.CollectUnusedShots(sys);
            if this.m_uploadIndex >= 0 && this.m_uploadIndex < ArraySize(unused) {
                let shot = unused[this.m_uploadIndex];
                if IsDefined(shot) {
                    shot.brightnessLevel = (shot.brightnessLevel + 1) % 4;
                    OCSUIFactory.ApplyBrightnessToImage(this.m_uploadPreviewImage, this.m_uploadBrightnessLabel, shot.brightnessLevel);
                }
            }
        }
        return true;
    }

    protected cb func OnUploadPhoto(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if !IsDefined(sys) {
                return true;
            }

            let unused = this.m_owner.CollectUnusedShots(sys);
            if ArraySize(unused) == 0 {
                this.SetStatus(
                    "No unused Photo Mode captures left! Take a new photo in Photo Mode (N) and hit Refresh.",
                    new HDRColor(0.95, 0.60, 0.25, 1.0)
                );
                return true;
            }

            if this.m_uploadIndex >= ArraySize(unused) {
                this.m_uploadIndex = 0;
            }

            let activeReqCheck: WhaleSpicyRequest;
            if this.m_uploadIsNSFW && !sys.GetActiveWhaleSpicyRequest(activeReqCheck) {
                this.m_uploadIsNSFW = false;
                this.SetStatus(
                    "SPICY uploads require an active Whale Spicy Request! Switched back to FASHION feed.",
                    new HDRColor(0.95, 0.60, 0.25, 1.0)
                );
                this.m_owner.RefreshUI();
                return true;
            }

            let shot = unused[this.m_uploadIndex];
            if NotEquals(shot.isNSFW, this.m_uploadIsNSFW) {
                shot.isNSFW = this.m_uploadIsNSFW;
                shot.caption = CommentPool.GetVibeCaptionForFeed(shot.vibeIndex, shot.isNSFW, shot.screenshotIndex);
            }
            let post = sys.UploadPhotoModeShot(shot);

            // Reset back to FASHION if no active Spicy request remains
            let postReqCheck: WhaleSpicyRequest;
            if !sys.GetActiveWhaleSpicyRequest(postReqCheck) {
                this.m_uploadIsNSFW = false;
            }

            this.m_hasLoadedUploadPreview = false;
            this.m_lastUploadPreviewHash = 0u;
            this.m_owner.OnPhotoUploaded(shot.pathHash);

            let milestone = sys.GetLastMilestoneBanner();
            if StrLen(milestone) > 0 {
                this.SetStatus(
                    s"\(milestone)  |  Uploaded '\(post.photoTitle)' for €$\(post.earnings) (Moved to Gallery)",
                    new HDRColor(1.0, 0.88, 0.30, 1.0)
                );
            } else {
                this.SetStatus(
                    s"Uploaded '\(post.photoTitle)' for €$\(post.earnings) (+€$150 Original Bonus)! Moved to Gallery.",
                    new HDRColor(0.30, 0.98, 0.65, 1.0)
                );
            }

            this.m_owner.RefreshUI();
        }
        return true;
    }

    protected cb func OnBuyJigJigAd(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if IsDefined(sys) {
                let msg = "";
                let ok = sys.BuyJigJigAd(msg);
                this.SetStatus(
                    msg,
                    ok ? new HDRColor(0.30, 0.98, 0.65, 1.0) : new HDRColor(0.95, 0.55, 0.25, 1.0)
                );
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnBuyCorpoFeature(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if IsDefined(sys) {
                let msg = "";
                let ok = sys.BuyCorpoFeature(msg);
                this.SetStatus(
                    msg,
                    ok ? new HDRColor(1.0, 0.88, 0.30, 1.0) : new HDRColor(0.95, 0.55, 0.25, 1.0)
                );
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnBuyViralPush(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if IsDefined(sys) {
                let msg = "";
                let ok = sys.BuyViralPush(msg);
                this.SetStatus(
                    msg,
                    ok ? new HDRColor(0.30, 0.98, 0.65, 1.0) : new HDRColor(0.95, 0.55, 0.25, 1.0)
                );
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    public func Refresh(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if !IsDefined(this.m_owner) {
            return;
        }
        let game = this.m_owner.GetGame();
        let gallery = this.m_owner.GetGallery();

        if IsDefined(this.m_uploadCollabText) {
            let collab: RivalCollabInfo;
            if sys.GetActiveCollab(collab) {
                let reqVibe = CommentPool.GetVibeNameForFeed(collab.requiredVibeIndex, false);
                this.m_uploadCollabText.SetVisible(true);
                this.m_uploadCollabText.SetText(
                    s"RIVAL COLLAB DM from @\(collab.handle): \"\(collab.dmPrompt)\"  ->  Set Vibe to [\(reqVibe)] & upload for +€$\(collab.bonusEddies) & +\(collab.bonusSubs) subs!"
                );
            } else {
                this.m_uploadCollabText.SetVisible(false);
            }
        }

        let whaleReq: WhaleSpicyRequest;
        let hasWhaleReq = sys.GetActiveWhaleSpicyRequest(whaleReq);
        if !hasWhaleReq && this.m_uploadIsNSFW {
            this.m_uploadIsNSFW = false;
        }

        if IsDefined(this.m_uploadWhaleReqText) {
            if hasWhaleReq {
                let wVibe = CommentPool.GetVibeName(whaleReq.requiredVibeIndex);
                let wCash = OCSSettings.ScaleEddies(game, whaleReq.bonusEddies);
                this.m_uploadWhaleReqText.SetVisible(true);
                this.m_uploadWhaleReqText.SetText(
                    s"WHALE SPICY DM from @\(whaleReq.whaleHandle): \"\(whaleReq.dmPrompt)\"  ->  Set [FEED: SPICY] + Vibe [\(wVibe)] for +€$\(wCash)!"
                );
            } else {
                this.m_uploadWhaleReqText.SetVisible(false);
            }
        }

        if IsDefined(this.m_uploadFeedBtnBg) {
            if this.m_uploadIsNSFW {
                this.m_uploadFeedBtnBg.SetTintColor(new HDRColor(0.72, 0.10, 0.42, 1.0));
            } else if hasWhaleReq {
                this.m_uploadFeedBtnBg.SetTintColor(new HDRColor(0.10, 0.44, 0.56, 1.0));
            } else {
                this.m_uploadFeedBtnBg.SetTintColor(new HDRColor(0.14, 0.30, 0.40, 1.0));
            }
        }
        if IsDefined(this.m_uploadFeedBtnLabel) {
            this.m_uploadFeedBtnLabel.SetText(this.m_uploadIsNSFW ? "FEED: SPICY" : "FEED: FASHION");
        }

        if IsDefined(this.m_promoStatusText) {
            let subActive = sys.HasPromoSubBoost();
            let whaleActive = sys.HasPromoWhaleBoost();
            let viralActive = sys.HasPromoViralBoost();
            let activeParts = "";
            if subActive {
                activeParts += "[JIG-JIG AD +50% SUBS]";
            }
            if whaleActive {
                if StrLen(activeParts) > 0 { activeParts += "  +  "; }
                activeParts += "[CORPO WHALE GUARANTEED]";
            }
            if viralActive {
                if StrLen(activeParts) > 0 { activeParts += "  +  "; }
                activeParts += "[VIRAL PUSH SUB BURST]";
            }
            if StrLen(activeParts) > 0 {
                let tint = (subActive || viralActive) ? new HDRColor(0.30, 0.98, 0.65, 1.0) : new HDRColor(1.0, 0.88, 0.30, 1.0);
                this.m_promoStatusText.SetTintColor(tint);
                this.m_promoStatusText.SetText(s"Active for Next Upload: \(activeParts)");
            } else {
                this.m_promoStatusText.SetTintColor(new HDRColor(0.76, 0.80, 0.90, 1.0));
                this.m_promoStatusText.SetText("Active for Next Upload: None — buy a booster below to power up your next drop!");
            }
        }

        let isLoading = IsDefined(gallery) && gallery.IsLoading();
        let totalCount = IsDefined(gallery) ? gallery.GetShotCount() : 0;

        if isLoading && totalCount == 0 {
            if IsDefined(this.m_uploadPreviewImage) {
                this.m_uploadPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_uploadPreviewPlaceholder) {
                this.m_uploadPreviewPlaceholder.SetVisible(true);
                this.m_uploadPreviewPlaceholder.SetText("Scanning Pictures\\Cyberpunk 2077...");
            }
            if IsDefined(this.m_uploadTitleText) {
                this.m_uploadTitleText.SetText("Loading Photo Mode Gallery...");
            }
            if IsDefined(this.m_uploadBadgeText) {
                this.m_uploadBadgeText.SetText("");
            }
            if IsDefined(this.m_uploadCaptionText) {
                this.m_uploadCaptionText.SetText("");
            }
            return;
        }

        let unused = this.m_owner.CollectUnusedShots(sys);
        let unusedCount = ArraySize(unused);

        if unusedCount == 0 {
            if IsDefined(this.m_uploadPreviewImage) {
                this.m_uploadPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_uploadPreviewPlaceholder) {
                this.m_uploadPreviewPlaceholder.SetVisible(true);
                this.m_uploadPreviewPlaceholder.SetText(
                    totalCount > 0 ? "All captures already uploaded!" : "No Photo Mode shots found"
                );
            }
            if IsDefined(this.m_uploadTitleText) {
                this.m_uploadTitleText.SetText(
                    totalCount > 0 ? "All Captures Published to Gallery" : "No Captures in Pictures\\Cyberpunk 2077"
                );
            }
            if IsDefined(this.m_uploadBadgeText) {
                this.m_uploadBadgeText.SetTintColor(new HDRColor(0.95, 0.65, 0.25, 1.0));
                this.m_uploadBadgeText.SetText("Open Photo Mode (N), snap a fresh photo, then click Refresh.");
            }
            if IsDefined(this.m_uploadCaptionText) {
                this.m_uploadCaptionText.SetText("Check the GALLERY tab to view your published photos and comments.");
            }
            return;
        }

        if this.m_uploadIndex < 0 || this.m_uploadIndex >= unusedCount {
            this.m_uploadIndex = 0;
        }

        let shot = unused[this.m_uploadIndex];
        if !IsDefined(shot) {
            return;
        }
        if NotEquals(shot.isNSFW, this.m_uploadIsNSFW) {
            shot.isNSFW = this.m_uploadIsNSFW;
            shot.caption = CommentPool.GetVibeCaptionForFeed(shot.vibeIndex, shot.isNSFW, shot.screenshotIndex);
        }

        if IsDefined(this.m_uploadPreviewPlaceholder) {
            this.m_uploadPreviewPlaceholder.SetVisible(false);
        }
        if IsDefined(this.m_uploadPreviewImage) {
            this.m_uploadPreviewImage.SetVisible(true);
            if !this.m_hasLoadedUploadPreview || this.m_lastUploadPreviewHash != shot.pathHash {
                gallery.LoadPreview(this.m_uploadPreviewImage, shot);
                this.m_lastUploadPreviewHash = shot.pathHash;
                this.m_hasLoadedUploadPreview = true;
            }
            OCSUIFactory.ApplyBrightnessToImage(this.m_uploadPreviewImage, this.m_uploadBrightnessLabel, shot.brightnessLevel);
        }

        if IsDefined(this.m_uploadTitleText) {
            this.m_uploadTitleText.SetText(
                s"Ready to Upload [\(this.m_uploadIndex + 1)/\(unusedCount)]: \(shot.displayTitle)"
            );
        }

        if IsDefined(this.m_uploadBadgeText) {
            if this.m_uploadIsNSFW {
                this.m_uploadBadgeText.SetTintColor(new HDRColor(1.0, 0.34, 0.72, 1.0));
                this.m_uploadBadgeText.SetText("[SPICY VAULT]  +45% Cash & Whale Tips  |  -35% Subs");
            } else if hasWhaleReq {
                this.m_uploadBadgeText.SetTintColor(new HDRColor(0.35, 0.94, 1.0, 1.0));
                this.m_uploadBadgeText.SetText("[FASHION FEED]  +40% Subs / -35% Cash  |  (SPICY Unlocked by Whale Request!)");
            } else {
                this.m_uploadBadgeText.SetTintColor(new HDRColor(0.35, 0.94, 1.0, 1.0));
                this.m_uploadBadgeText.SetText("[FASHION FEED]  +40% Subs (Viral Growth)  |  -35% Cash");
            }
        }

        if IsDefined(this.m_uploadCaptionText) {
            this.m_uploadCaptionText.SetText(s"Vibe [\(CommentPool.GetVibeNameForFeed(shot.vibeIndex, shot.isNSFW))]: \"\(shot.caption)\"");
        }
    }
}
