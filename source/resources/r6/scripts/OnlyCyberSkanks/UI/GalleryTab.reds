module OnlyCyberSkanks.UI

import OnlyCyberSkanks.Data.*

public class OCSGalleryTabController extends inkLogicController {
    private let m_owner: wref<OnlyCyberSkanksPageController>;
    private let m_rootPanel: wref<inkVerticalPanel>;

    private let m_publishedIndex: Int32;
    private let m_galleryFilter: Int32;
    private let m_lastPublishedPreviewHash: Uint32;
    private let m_hasLoadedPublishedPreview: Bool;

    private let m_galFilterAllBg: wref<inkRectangle>;
    private let m_galFilterAllLabel: wref<inkText>;
    private let m_galFilterSfwBg: wref<inkRectangle>;
    private let m_galFilterSfwLabel: wref<inkText>;
    private let m_galFilterNsfwBg: wref<inkRectangle>;
    private let m_galFilterNsfwLabel: wref<inkText>;
    private let m_publishedPreviewImage: wref<inkImage>;
    private let m_publishedPreviewPlaceholder: wref<inkText>;
    private let m_publishedCounterText: wref<inkText>;
    private let m_galleryBrightnessLabel: wref<inkText>;
    private let m_galleryReplyLabel: wref<inkText>;
    private let m_publishedTitleText: wref<inkText>;
    private let m_publishedMetaText: wref<inkText>;
    private let m_publishedCaptionText: wref<inkText>;
    private let m_publishedCommentsContainer: wref<inkVerticalPanel>;
    private let m_galleryHighlightsText: wref<inkText>;
    private let m_galleryStatusText: wref<inkText>;

    public func Build(owner: ref<OnlyCyberSkanksPageController>, parent: ref<inkVerticalPanel>) -> ref<inkVerticalPanel> {
        this.m_owner = owner;
        this.m_publishedIndex = 0;
        this.m_galleryFilter = 0;
        this.m_lastPublishedPreviewHash = 0u;
        this.m_hasLoadedPublishedPreview = false;

        let page = new inkVerticalPanel();
        page.SetName(n"GalleryPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 10.0));
        page.SetVisible(false);
        page.AttachController(this);
        page.Reparent(parent);
        this.m_rootPanel = page;

        // Cinema Split Layout (Creator Sidebar hides on GALLERY)
        let galleryRow = new inkHorizontalPanel();
        galleryRow.SetChildMargin(new inkMargin(0.0, 0.0, 28.0, 0.0));
        galleryRow.Reparent(page);

        // LEFT: Full-Height 16:9 Photo Frame (1760x990)
        let previewOuter = new inkCanvas();
        previewOuter.SetName(n"PublishedPreviewFrame");
        previewOuter.SetSize(new Vector2(1760.0, 990.0));
        previewOuter.SetInteractive(true);
        previewOuter.RegisterToCallback(n"OnAxis", this, n"OnGalleryScroll");
        previewOuter.Reparent(galleryRow);

        let previewBorder = new inkRectangle();
        previewBorder.SetAnchor(inkEAnchor.Fill);
        previewBorder.SetTintColor(new HDRColor(0.35, 0.90, 1.0, 1.0));
        previewBorder.Reparent(previewOuter);

        let previewInner = new inkCanvas();
        previewInner.SetAnchor(inkEAnchor.Fill);
        previewInner.SetMargin(new inkMargin(5.0, 5.0, 5.0, 5.0));
        previewInner.Reparent(previewOuter);

        let previewBg = new inkRectangle();
        previewBg.SetAnchor(inkEAnchor.Fill);
        previewBg.SetTintColor(new HDRColor(0.04, 0.02, 0.08, 1.0));
        previewBg.Reparent(previewInner);

        let previewImg = new inkImage();
        previewImg.SetName(n"PublishedPreviewImage");
        previewImg.SetAnchor(inkEAnchor.Fill);
        previewImg.SetFitToContent(false);
        previewImg.SetVisible(false);
        previewImg.Reparent(previewInner);
        this.m_publishedPreviewImage = previewImg;

        let placeholder = OCSUIFactory.CreateText("No published photos yet.", 40, new HDRColor(0.85, 0.85, 0.92, 1.0));
        placeholder.SetAnchor(inkEAnchor.Centered);
        placeholder.SetAnchorPoint(new Vector2(0.5, 0.5));
        placeholder.Reparent(previewInner);
        this.m_publishedPreviewPlaceholder = placeholder;

        // RIGHT: Framed Controls, Info & Fan Comments Drawer (840x990)
        let drawerOuter = new inkCanvas();
        drawerOuter.SetName(n"GalleryCommentsDrawer");
        drawerOuter.SetSize(new Vector2(840.0, 990.0));
        drawerOuter.SetInteractive(true);
        drawerOuter.RegisterToCallback(n"OnAxis", this, n"OnGalleryScroll");
        drawerOuter.Reparent(galleryRow);

        let drawerBorder = new inkRectangle();
        drawerBorder.SetAnchor(inkEAnchor.Fill);
        drawerBorder.SetTintColor(new HDRColor(0.35, 0.85, 0.96, 0.85));
        drawerBorder.Reparent(drawerOuter);

        let drawerInner = new inkCanvas();
        drawerInner.SetAnchor(inkEAnchor.Fill);
        drawerInner.SetMargin(new inkMargin(4.0, 4.0, 4.0, 4.0));
        drawerInner.Reparent(drawerOuter);

        let drawerBg = new inkRectangle();
        drawerBg.SetAnchor(inkEAnchor.Fill);
        drawerBg.SetTintColor(new HDRColor(0.06, 0.04, 0.12, 1.0));
        drawerBg.Reparent(drawerInner);

        let infoCol = new inkVerticalPanel();
        infoCol.SetAnchor(inkEAnchor.Fill);
        infoCol.SetMargin(new inkMargin(26.0, 22.0, 26.0, 22.0));
        infoCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 14.0));
        infoCol.Reparent(drawerInner);

        // Feed Area Filter Row: ALL | FASHION | SPICY
        let filterRow = new inkHorizontalPanel();
        filterRow.SetChildMargin(new inkMargin(0.0, 0.0, 12.0, 0.0));
        filterRow.Reparent(infoCol);

        let fAllBtn = OCSUIFactory.CreateTabButton(this, "ALL", n"OnGalleryFilterAll", 252.0);
        fAllBtn.SetSize(new Vector2(252.0, 50.0));
        this.m_galFilterAllBg = fAllBtn.GetWidget(n"Bg") as inkRectangle;
        this.m_galFilterAllLabel = fAllBtn.GetWidget(n"Label") as inkText;
        fAllBtn.Reparent(filterRow);

        let fSfwBtn = OCSUIFactory.CreateTabButton(this, "FASHION", n"OnGalleryFilterSFW", 252.0);
        fSfwBtn.SetSize(new Vector2(252.0, 50.0));
        this.m_galFilterSfwBg = fSfwBtn.GetWidget(n"Bg") as inkRectangle;
        this.m_galFilterSfwLabel = fSfwBtn.GetWidget(n"Label") as inkText;
        fSfwBtn.Reparent(filterRow);

        let fNsfwBtn = OCSUIFactory.CreateTabButton(this, "SPICY", n"OnGalleryFilterNSFW", 252.0);
        fNsfwBtn.SetSize(new Vector2(252.0, 50.0));
        this.m_galFilterNsfwBg = fNsfwBtn.GetWidget(n"Bg") as inkRectangle;
        this.m_galFilterNsfwLabel = fNsfwBtn.GetWidget(n"Label") as inkText;
        fNsfwBtn.Reparent(filterRow);

        // Navigation & Action controls
        let navRow = new inkHorizontalPanel();
        navRow.SetChildMargin(new inkMargin(0.0, 0.0, 14.0, 0.0));
        navRow.Reparent(infoCol);

        let prevPubBtn = OCSUIFactory.CreateButton(this, "< PREV", n"OnPrevPublished", new HDRColor(0.22, 0.22, 0.36, 1.0), 380.0);
        prevPubBtn.Reparent(navRow);

        let nextPubBtn = OCSUIFactory.CreateButton(this, "NEXT >", n"OnNextPublished", new HDRColor(0.22, 0.22, 0.36, 1.0), 380.0);
        nextPubBtn.Reparent(navRow);

        let utilRow = new inkHorizontalPanel();
        utilRow.SetChildMargin(new inkMargin(0.0, 0.0, 10.0, 0.0));
        utilRow.Reparent(infoCol);

        let setAvatarBtn = OCSUIFactory.CreateButton(this, "AVATAR", n"OnSetPublishedAvatar", new HDRColor(0.36, 0.14, 0.54, 1.0), 182.0);
        setAvatarBtn.Reparent(utilRow);

        let brightBtn = OCSUIFactory.CreateButton(this, "BRIGHT: 100%", n"OnCycleGalleryBrightness", new HDRColor(0.38, 0.28, 0.08, 1.0), 210.0);
        this.m_galleryBrightnessLabel = brightBtn.GetWidget(n"Label") as inkText;
        brightBtn.Reparent(utilRow);

        let replyBtn = OCSUIFactory.CreateButton(this, "REPLY FANS", n"OnReplyToFans", new HDRColor(0.62, 0.08, 0.36, 1.0), 192.0);
        this.m_galleryReplyLabel = replyBtn.GetWidget(n"Label") as inkText;
        replyBtn.Reparent(utilRow);

        let removeBtn = OCSUIFactory.CreateButton(this, "REMOVE", n"OnRemovePublishedPhoto", new HDRColor(0.50, 0.12, 0.16, 1.0), 166.0);
        removeBtn.Reparent(utilRow);

        let counterText = OCSUIFactory.CreateText("Photo 0 / 0  (Scroll wheel or < / >)", 26, new HDRColor(0.84, 0.92, 1.0, 1.0));
        counterText.SetWrapping(true, 780.0);
        counterText.Reparent(infoCol);
        this.m_publishedCounterText = counterText;

        let pubTitle = OCSUIFactory.CreateText("Published Photo", 36, new HDRColor(1.0, 0.88, 0.35, 1.0));
        pubTitle.SetWrapping(true, 780.0);
        pubTitle.Reparent(infoCol);
        this.m_publishedTitleText = pubTitle;

        let pubMeta = OCSUIFactory.CreateText("", 28, new HDRColor(0.30, 0.98, 0.65, 1.0));
        pubMeta.SetWrapping(true, 780.0);
        pubMeta.Reparent(infoCol);
        this.m_publishedMetaText = pubMeta;

        let pubCaption = OCSUIFactory.CreateText("", 26, new HDRColor(1.0, 1.0, 1.0, 1.0));
        pubCaption.SetWrapping(true, 780.0);
        pubCaption.Reparent(infoCol);
        this.m_publishedCaptionText = pubCaption;

        let commentsHeader = OCSUIFactory.CreateText("FAN COMMENTS", 30, new HDRColor(0.40, 0.95, 1.0, 1.0));
        commentsHeader.SetMargin(new inkMargin(0.0, 12.0, 0.0, 0.0));
        commentsHeader.Reparent(infoCol);

        let commentsContainer = new inkVerticalPanel();
        commentsContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        commentsContainer.Reparent(infoCol);
        this.m_publishedCommentsContainer = commentsContainer;

        let galleryHighlights = OCSUIFactory.CreateText("", 24, new HDRColor(1.0, 0.88, 0.35, 1.0));
        galleryHighlights.SetMargin(new inkMargin(0.0, 16.0, 0.0, 0.0));
        galleryHighlights.SetWrapping(true, 780.0);
        galleryHighlights.Reparent(infoCol);
        this.m_galleryHighlightsText = galleryHighlights;

        let galleryStatus = OCSUIFactory.CreateText("", 24, new HDRColor(0.90, 0.94, 1.0, 1.0));
        galleryStatus.SetWrapping(true, 780.0);
        galleryStatus.Reparent(infoCol);
        this.m_galleryStatusText = galleryStatus;

        return page;
    }

    public func SetVisible(vis: Bool) -> Void {
        if IsDefined(this.m_rootPanel) {
            this.m_rootPanel.SetVisible(vis);
        }
    }

    public func ResetPreviewCache() -> Void {
        this.m_hasLoadedPublishedPreview = false;
        this.m_lastPublishedPreviewHash = 0u;
    }

    public func ResetIndex() -> Void {
        this.m_publishedIndex = 0;
    }

    public func FocusPhotoByHash(sys: ref<OnlyCyberSkanksSystem>, pathHash: Uint32) -> Void {
        this.m_galleryFilter = 0;
        this.ResetPreviewCache();
        let publishedAfter = this.CollectFilteredPublished(sys);
        let pIdx: Int32 = 0;
        while pIdx < ArraySize(publishedAfter) {
            if publishedAfter[pIdx].pathHash == pathHash {
                this.m_publishedIndex = pIdx;
                break;
            }
            pIdx += 1;
        }
    }

    private func CollectFilteredPublished(sys: ref<OnlyCyberSkanksSystem>) -> array<ref<PhotoModeShot>> {
        if !IsDefined(this.m_owner) {
            let empty: array<ref<PhotoModeShot>>;
            return empty;
        }
        let allPub = this.m_owner.CollectAllPublishedShots(sys);
        if this.m_galleryFilter == 0 || !IsDefined(sys) {
            return allPub;
        }
        let filtered: array<ref<PhotoModeShot>>;
        let wantNSFW = this.m_galleryFilter == 2;
        for shot in allPub {
            if IsDefined(shot) && Equals(sys.IsPhotoNSFW(shot.pathHash), wantNSFW) {
                ArrayPush(filtered, shot);
            }
        }
        return filtered;
    }

    protected cb func OnGalleryFilterAll(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            this.m_galleryFilter = 0;
            this.m_publishedIndex = 0;
            this.ResetPreviewCache();
            this.m_owner.RefreshUI();
        }
        return true;
    }

    protected cb func OnGalleryFilterSFW(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            this.m_galleryFilter = 1;
            this.m_publishedIndex = 0;
            this.ResetPreviewCache();
            this.m_owner.RefreshUI();
        }
        return true;
    }

    protected cb func OnGalleryFilterNSFW(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            this.m_galleryFilter = 2;
            this.m_publishedIndex = 0;
            this.ResetPreviewCache();
            this.m_owner.RefreshUI();
        }
        return true;
    }

    protected cb func OnGalleryScroll(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"mouse_wheel") && IsDefined(this.m_owner) {
            let axis = evt.GetAxisData();
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let published = this.CollectFilteredPublished(sys);
            let count = ArraySize(published);
            if count > 1 {
                if axis > 0.0 {
                    this.m_publishedIndex = (this.m_publishedIndex - 1 + count) % count;
                    this.m_owner.RefreshUI();
                } else if axis < 0.0 {
                    this.m_publishedIndex = (this.m_publishedIndex + 1) % count;
                    this.m_owner.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnPrevPublished(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let published = this.CollectFilteredPublished(sys);
            let count = ArraySize(published);
            if count > 0 {
                this.m_publishedIndex = (this.m_publishedIndex - 1 + count) % count;
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnNextPublished(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let published = this.CollectFilteredPublished(sys);
            let count = ArraySize(published);
            if count > 0 {
                this.m_publishedIndex = (this.m_publishedIndex + 1) % count;
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnCycleGalleryBrightness(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if !IsDefined(sys) {
                return true;
            }
            let published = this.CollectFilteredPublished(sys);
            if this.m_publishedIndex >= 0 && this.m_publishedIndex < ArraySize(published) {
                let shot = published[this.m_publishedIndex];
                if IsDefined(shot) {
                    let nextLv = (sys.GetPhotoBrightnessLevel(shot.pathHash) + 1) % 4;
                    sys.SetPhotoBrightnessLevel(shot.pathHash, nextLv);
                    OCSUIFactory.ApplyBrightnessToImage(this.m_publishedPreviewImage, this.m_galleryBrightnessLabel, nextLv);
                }
            }
        }
        return true;
    }

    protected cb func OnSetPublishedAvatar(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let published = this.CollectFilteredPublished(sys);
            if IsDefined(sys) && this.m_publishedIndex >= 0 && this.m_publishedIndex < ArraySize(published) {
                let shot = published[this.m_publishedIndex];
                sys.SetProfilePhotoHash(shot.pathHash);
                if IsDefined(this.m_galleryStatusText) {
                    this.m_galleryStatusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.m_galleryStatusText.SetText(s"Profile Avatar updated to '\(shot.displayTitle)'!");
                }
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnReplyToFans(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let published = this.CollectFilteredPublished(sys);
            if IsDefined(sys) && this.m_publishedIndex >= 0 && this.m_publishedIndex < ArraySize(published) {
                let shot = published[this.m_publishedIndex];
                let replies = CommentPool.GetCreatorReplies();
                let body = replies[RandRange(0, ArraySize(replies))];
                let gainedSubs: Int32 = 0;
                let gainedEddies: Int32 = 0;
                if sys.PostCreatorReply(shot.pathHash, body, gainedSubs, gainedEddies) {
                    if IsDefined(this.m_galleryStatusText) {
                        this.m_galleryStatusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                        this.m_galleryStatusText.SetText(s"Replied to fans! Bonus: +€$\(gainedEddies) tips & +\(gainedSubs) subs.");
                    }
                } else {
                    if IsDefined(this.m_galleryStatusText) {
                        this.m_galleryStatusText.SetTintColor(new HDRColor(0.95, 0.65, 0.25, 1.0));
                        this.m_galleryStatusText.SetText("You've already replied to fans on this photo (1 reply max per photo).");
                    }
                }
                this.m_owner.RefreshUI();
            }
        }
        return true;
    }

    protected cb func OnRemovePublishedPhoto(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            if !IsDefined(sys) {
                return true;
            }
            let published = this.CollectFilteredPublished(sys);
            if this.m_publishedIndex >= 0 && this.m_publishedIndex < ArraySize(published) {
                let shot = published[this.m_publishedIndex];
                if IsDefined(shot) && sys.RemovePublishedPhoto(shot.pathHash) {
                    this.ResetPreviewCache();
                    if this.m_publishedIndex > 0 {
                        this.m_publishedIndex -= 1;
                    }
                    this.m_owner.OnPhotoRemovedFromGallery();
                    if IsDefined(this.m_galleryStatusText) {
                        this.m_galleryStatusText.SetTintColor(new HDRColor(1.0, 0.72, 0.30, 1.0));
                        this.m_galleryStatusText.SetText(s"Removed '\(shot.displayTitle)' from Gallery — returned to the UPLOAD tab!");
                    }
                    this.m_owner.RefreshUI();
                }
            }
        }
        return true;
    }

    public func Refresh(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if !IsDefined(this.m_owner) {
            return;
        }
        let gallery = this.m_owner.GetGallery();

        let sfwCount = sys.GetSFWUploadCount();
        let nsfwCount = sys.GetNSFWUploadCount();
        let allCount = sfwCount + nsfwCount;
        let idleTint = new HDRColor(0.18, 0.18, 0.28, 1.0);
        if IsDefined(this.m_galFilterAllBg) {
            this.m_galFilterAllBg.SetTintColor(this.m_galleryFilter == 0 ? new HDRColor(0.36, 0.26, 0.56, 1.0) : idleTint);
        }
        if IsDefined(this.m_galFilterAllLabel) {
            this.m_galFilterAllLabel.SetText(s"ALL (\(allCount))");
        }
        if IsDefined(this.m_galFilterSfwBg) {
            this.m_galFilterSfwBg.SetTintColor(this.m_galleryFilter == 1 ? new HDRColor(0.10, 0.44, 0.56, 1.0) : idleTint);
        }
        if IsDefined(this.m_galFilterSfwLabel) {
            this.m_galFilterSfwLabel.SetText(s"FASHION (\(sfwCount))");
        }
        if IsDefined(this.m_galFilterNsfwBg) {
            this.m_galFilterNsfwBg.SetTintColor(this.m_galleryFilter == 2 ? new HDRColor(0.72, 0.10, 0.42, 1.0) : idleTint);
        }
        if IsDefined(this.m_galFilterNsfwLabel) {
            this.m_galFilterNsfwLabel.SetText(s"SPICY (\(nsfwCount))");
        }

        let published = this.CollectFilteredPublished(sys);
        let count = ArraySize(published);

        if IsDefined(this.m_galleryHighlightsText) {
            this.m_galleryHighlightsText.SetText(
                s"PORTFOLIO: \(sys.GetOriginalUploadCount()) Photos  |  Best Post: €$\(sys.GetBestPostEarnings())  |  Most Likes: \(sys.GetBestPostLikes())"
            );
        }

        if IsDefined(this.m_publishedCommentsContainer) {
            this.m_publishedCommentsContainer.RemoveAllChildren();
        }

        if count == 0 {
            if IsDefined(this.m_publishedPreviewImage) {
                this.m_publishedPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_publishedPreviewPlaceholder) {
                this.m_publishedPreviewPlaceholder.SetVisible(true);
                this.m_publishedPreviewPlaceholder.SetText("No published photos yet");
            }
            if IsDefined(this.m_publishedCounterText) {
                this.m_publishedCounterText.SetText("Photo 0 / 0");
            }
            if IsDefined(this.m_publishedTitleText) {
                this.m_publishedTitleText.SetText("Your Gallery is Empty");
            }
            if IsDefined(this.m_publishedMetaText) {
                this.m_publishedMetaText.SetTintColor(new HDRColor(0.95, 0.65, 0.25, 1.0));
                this.m_publishedMetaText.SetText("Go to the UPLOAD tab to publish your first Photo Mode capture!");
            }
            if IsDefined(this.m_publishedCaptionText) {
                this.m_publishedCaptionText.SetText("");
            }
            return;
        }

        if this.m_publishedIndex < 0 || this.m_publishedIndex >= count {
            this.m_publishedIndex = 0;
        }

        let shot = published[this.m_publishedIndex];
        if !IsDefined(shot) {
            return;
        }

        if IsDefined(this.m_publishedPreviewPlaceholder) {
            this.m_publishedPreviewPlaceholder.SetVisible(false);
        }
        if IsDefined(this.m_publishedPreviewImage) {
            this.m_publishedPreviewImage.SetVisible(true);
            if !this.m_hasLoadedPublishedPreview || this.m_lastPublishedPreviewHash != shot.pathHash {
                if IsDefined(gallery) {
                    gallery.LoadPreview(this.m_publishedPreviewImage, shot);
                }
                this.m_lastPublishedPreviewHash = shot.pathHash;
                this.m_hasLoadedPublishedPreview = true;
            }
            OCSUIFactory.ApplyBrightnessToImage(
                this.m_publishedPreviewImage,
                this.m_galleryBrightnessLabel,
                sys.GetPhotoBrightnessLevel(shot.pathHash)
            );
        }

        if IsDefined(this.m_publishedCounterText) {
            this.m_publishedCounterText.SetText(s"Photo \(this.m_publishedIndex + 1) / \(count)   (Scroll wheel or < / >)");
        }

        if IsDefined(this.m_publishedTitleText) {
            let avTag = (shot.pathHash == sys.GetProfilePhotoHash() && shot.pathHash != 0u) ? "  [AVATAR]" : "";
            this.m_publishedTitleText.SetText(s"\(shot.displayTitle)\(avTag)");
        }

        if IsDefined(this.m_galleryReplyLabel) {
            this.m_galleryReplyLabel.SetText(sys.HasRepliedToPhoto(shot.pathHash) ? "REPLIED" : "REPLY FANS");
        }

        let post: UploadedPost;
        let hasSessionPost = sys.FindPostByPhotoHash(shot.pathHash, post);
        let isPostNSFW = sys.IsPhotoNSFW(shot.pathHash);
        let feedTag = isPostNSFW ? "[SPICY VAULT]" : "[FASHION FEED]";
        if hasSessionPost {
            if IsDefined(this.m_publishedMetaText) {
                this.m_publishedMetaText.SetTintColor(isPostNSFW ? new HDRColor(1.0, 0.34, 0.72, 1.0) : new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_publishedMetaText.SetText(s"\(feedTag)  Post #\(post.id)  |  Likes: \(post.likes)  |  Earned €$\(post.earnings)");
            }
            if IsDefined(this.m_publishedCaptionText) {
                this.m_publishedCaptionText.SetText(s"\"\(post.caption)\"");
            }
            if IsDefined(this.m_publishedCommentsContainer) {
                if ArraySize(post.comments) == 0 {
                    let archivedNote = OCSUIFactory.CreateText(
                        "Archived from an earlier session — post likes, earnings, and caption are permanently saved.",
                        25,
                        new HDRColor(0.75, 0.80, 0.88, 1.0)
                    );
                    archivedNote.SetWrapping(true, 780.0);
                    archivedNote.Reparent(this.m_publishedCommentsContainer);
                } else {
                    for comment in post.comments {
                        let tipLabel = comment.tipAmount > 0 ? s" [Tipped €$\(comment.tipAmount)]" : "";
                        let line = OCSUIFactory.CreateText(
                            s"> @\(comment.author): \(comment.body)\(tipLabel)",
                            25,
                            new HDRColor(0.86, 0.94, 1.0, 1.0)
                        );
                        line.SetWrapping(true, 780.0);
                        line.Reparent(this.m_publishedCommentsContainer);
                    }
                }
            }
        } else {
            if IsDefined(this.m_publishedMetaText) {
                this.m_publishedMetaText.SetTintColor(new HDRColor(0.40, 0.95, 1.0, 1.0));
                this.m_publishedMetaText.SetText("[PUBLISHED ON ONLY CYBERSKANKS — VERIFIED ORIGINAL]");
            }
            if IsDefined(this.m_publishedCaptionText) {
                this.m_publishedCaptionText.SetText("Uploaded in an earlier session. Permanently archived in your creator portfolio.");
            }
            if IsDefined(this.m_publishedCommentsContainer) {
                let note = OCSUIFactory.CreateText("Upload new shots on the UPLOAD tab to see live fan comments here.", 25, new HDRColor(0.75, 0.80, 0.88, 1.0));
                note.SetWrapping(true, 780.0);
                note.Reparent(this.m_publishedCommentsContainer);
            }
        }
    }
}
