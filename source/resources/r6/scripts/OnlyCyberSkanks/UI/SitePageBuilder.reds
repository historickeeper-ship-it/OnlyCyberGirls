module OnlyCyberSkanks.UI

import OnlyCyberSkanks.Data.*
import OnlyCyberSkanks.Integrations.*

// ============================================================================
// SHARED UI WIDGET FACTORY (USED BY SHELL & ALL MODULAR TAB CONTROLLERS)
// ============================================================================

public class OCSUIFactory {
    public static func CreateText(content: String, fontSize: Int32, color: HDRColor) -> ref<inkText> {
        let text = new inkText();
        text.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        text.SetFontStyle(n"Semi-Bold");
        text.SetFontSize(fontSize);
        text.SetTintColor(color);
        text.SetText(content);
        return text;
    }

    public static func CreateTabButton(target: ref<IScriptable>, label: String, callbackName: CName, width: Float) -> ref<inkCanvas> {
        let btn = new inkCanvas();
        btn.SetSize(new Vector2(width, 64.0));
        btn.SetInteractive(true);
        btn.RegisterToCallback(n"OnRelease", target, callbackName);

        let bg = new inkRectangle();
        bg.SetName(n"Bg");
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(new HDRColor(0.20, 0.20, 0.30, 1.0));
        bg.Reparent(btn);

        let txt = OCSUIFactory.CreateText(label, 30, new HDRColor(1.0, 1.0, 1.0, 1.0));
        txt.SetName(n"Label");
        txt.SetAnchor(inkEAnchor.Centered);
        txt.SetAnchorPoint(new Vector2(0.5, 0.5));
        txt.Reparent(btn);

        return btn;
    }

    public static func CreateButton(target: ref<IScriptable>, label: String, callbackName: CName, tint: HDRColor, width: Float) -> ref<inkCanvas> {
        let btn = new inkCanvas();
        btn.SetSize(new Vector2(width, 64.0));
        btn.SetInteractive(true);
        btn.RegisterToCallback(n"OnRelease", target, callbackName);

        let bg = new inkRectangle();
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(tint);
        bg.Reparent(btn);

        let txt = OCSUIFactory.CreateText(label, 30, new HDRColor(1.0, 1.0, 1.0, 1.0));
        txt.SetName(n"Label");
        txt.SetAnchor(inkEAnchor.Centered);
        txt.SetAnchorPoint(new Vector2(0.5, 0.5));
        txt.Reparent(btn);

        return btn;
    }

    public static func ApplyBrightnessToImage(img: wref<inkImage>, labelWidget: wref<inkText>, level: Int32) -> Void {
        let gain: Float = 1.0;
        let label = "BRIGHT: 100%";
        switch level {
            case 1:
                gain = 1.35;
                label = "BRIGHT: 135%";
                break;
            case 2:
                gain = 1.75;
                label = "BRIGHT: 175%";
                break;
            case 3:
                gain = 2.20;
                label = "BRIGHT: 220%";
                break;
            default:
                gain = 1.0;
                label = "BRIGHT: 100%";
                break;
        }
        let tint = new HDRColor(gain, gain, gain, 1.0);
        if IsDefined(img) {
            img.SetTintColor(tint);
        }
        if IsDefined(labelWidget) {
            labelWidget.SetText(label);
        }
    }
}

// ============================================================================
// MAIN SHELL CONTROLLER (NAV BAR, HEADER, CREATOR SIDEBAR & TAB COORDINATOR)
// Individual tab pages live in:
//   UI\LoginTab.reds, UploadTab.reds, GalleryTab.reds, ContactTab.reds,
//   RanksTab.reds, IncomeTab.reds, WhaleRequestsTab.reds
// ============================================================================

public class OnlyCyberSkanksPageController extends inkLogicController {
    private let m_game: GameInstance;
    private let m_root: wref<inkCompoundWidget>;
    private let m_gallery: ref<PhotoGalleryBridge>;

    // Screen & tab state (0 = Upload, 1 = Gallery, 2 = Contact, 3 = Ranks, 4 = Income, 5 = Whale Requests)
    private let m_isLoggedIn: Bool;
    private let m_activeTab: Int32;

    // Cached filtered shot lists
    private let m_cachedUnused: array<ref<PhotoModeShot>>;
    private let m_cachedPublished: array<ref<PhotoModeShot>>;
    private let m_shotListsDirty: Bool;

    // Modular Child Tab Controllers
    private let m_loginTab: ref<OCSLoginTabController>;
    private let m_uploadTab: ref<OCSUploadTabController>;
    private let m_galleryTab: ref<OCSGalleryTabController>;
    private let m_contactTab: ref<OCSContactTabController>;
    private let m_ranksTab: ref<OCSRanksTabController>;
    private let m_incomeTab: ref<OCSIncomeTabController>;
    private let m_whaleRequestsTab: ref<OCSWhaleRequestsTabController>;

    // Dashboard shell widgets
    private let m_dashboardPanel: wref<inkVerticalPanel>;
    private let m_accountHolderText: wref<inkText>;
    private let m_statsText: wref<inkText>;

    // Tab button backgrounds & Contact badge label
    private let m_tabUploadBg: wref<inkRectangle>;
    private let m_tabGalleryBg: wref<inkRectangle>;
    private let m_tabContactBg: wref<inkRectangle>;
    private let m_tabContactLabel: wref<inkText>;
    private let m_tabRanksBg: wref<inkRectangle>;
    private let m_tabIncomeBg: wref<inkRectangle>;
    private let m_tabWhaleRequestsBg: wref<inkRectangle>;

    // Persistent Right-Hand Creator Sidebar widgets
    private let m_sidebarFrame: wref<inkCanvas>;
    private let m_sideDailyText: wref<inkText>;
    private let m_sideDailyBarFill: wref<inkRectangle>;
    private let m_sideRivalText: wref<inkText>;
    private let m_sideRankBarLabel: wref<inkText>;
    private let m_sideRankBarFill: wref<inkRectangle>;
    private let m_sideMeetupText: wref<inkText>;
    private let m_sideStalkerHeader: wref<inkText>;
    private let m_sideStalkerText: wref<inkText>;
    private let m_sideActivityContainer: wref<inkVerticalPanel>;

    public func Initialize(
        game: GameInstance,
        requestsHandler: wref<inkISystemRequestsHandler>,
        preloadedGallery: ref<PhotoGalleryBridge>,
        root: ref<inkCompoundWidget>
    ) -> Void {
        this.m_game = game;
        this.m_root = root;
        this.m_isLoggedIn = false;
        this.m_activeTab = 0;
        this.m_shotListsDirty = true;

        NABridge.SetBrowserOpen(game, true);

        this.BuildLayout(root);

        root.RegisterToCallback(n"OnGalleryReady", this, n"OnGalleryReady");

        if IsDefined(preloadedGallery) && preloadedGallery.HasHandler() {
            this.m_gallery = preloadedGallery;
            this.m_gallery.SetEventTarget(root, n"OnGalleryReady");
            if !this.m_gallery.IsLoaded() && !this.m_gallery.IsLoading() {
                this.m_gallery.RequestScreenshots();
            } else if this.m_gallery.GetShotCount() > 0 {
                let sys = OnlyCyberSkanksSystem.GetInstance(game);
                if IsDefined(sys) && IsDefined(this.m_loginTab) {
                    let savedIdx = this.m_gallery.FindShotIndexByHash(sys.GetProfilePhotoHash());
                    this.m_loginTab.SyncPhotoIndex(savedIdx, this.m_gallery.GetShotCount());
                }
            }
        } else {
            this.m_gallery = new PhotoGalleryBridge();
            if !this.m_gallery.Initialize(game, requestsHandler, root, n"OnGalleryReady", true) {
                let err = "Could not access Photo Mode gallery handler (requires Cyberpunk 2077 2.2+).";
                if IsDefined(this.m_loginTab) {
                    this.m_loginTab.SetStatusText(err);
                }
                if IsDefined(this.m_uploadTab) {
                    this.m_uploadTab.SetStatusTextOnly(err);
                }
            }
        }

        this.RefreshUI();
    }

    public func Shutdown() -> Void {
        NABridge.SetBrowserOpen(this.m_game, false);
        if IsDefined(this.m_root) {
            this.m_root.UnregisterFromCallback(n"OnGalleryReady", this, n"OnGalleryReady");
            this.m_root = null;
        }
        if IsDefined(this.m_gallery) {
            this.m_gallery.ClearEventTarget();
            this.m_gallery = null;
        }
        ArrayClear(this.m_cachedUnused);
        ArrayClear(this.m_cachedPublished);
        this.m_shotListsDirty = true;
    }

    protected cb func OnUninitialize() -> Bool {
        this.Shutdown();
        return true;
    }

    // ------------------------------------------------------------------------
    // SHARED ACCESSORS & COORDINATOR METHODS FOR CHILD TAB CONTROLLERS
    // ------------------------------------------------------------------------

    public func GetGame() -> GameInstance {
        return this.m_game;
    }

    public func GetGallery() -> ref<PhotoGalleryBridge> {
        return this.m_gallery;
    }

    private func EnsureShotListsCached(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if !this.m_shotListsDirty {
            return;
        }
        ArrayClear(this.m_cachedUnused);
        ArrayClear(this.m_cachedPublished);
        if !IsDefined(this.m_gallery) || !IsDefined(sys) {
            return;
        }
        let all = this.m_gallery.GetShots();
        for shot in all {
            if IsDefined(shot) {
                if sys.HasUploadedShot(shot.pathHash) {
                    ArrayPush(this.m_cachedPublished, shot);
                } else {
                    ArrayPush(this.m_cachedUnused, shot);
                }
            }
        }
        this.m_shotListsDirty = false;
    }

    public func CollectUnusedShots(sys: ref<OnlyCyberSkanksSystem>) -> array<ref<PhotoModeShot>> {
        this.EnsureShotListsCached(sys);
        return this.m_cachedUnused;
    }

    public func CollectAllPublishedShots(sys: ref<OnlyCyberSkanksSystem>) -> array<ref<PhotoModeShot>> {
        this.EnsureShotListsCached(sys);
        return this.m_cachedPublished;
    }

    public func InvalidateShotLists() -> Void {
        this.m_shotListsDirty = true;
    }

    public func RequestGalleryRefresh() -> Bool {
        if IsDefined(this.m_gallery) && this.m_gallery.RequestScreenshots() {
            if IsDefined(this.m_uploadTab) {
                this.m_uploadTab.SetStatusTextOnly("Refreshing Pictures\\Cyberpunk 2077...");
            }
            if IsDefined(this.m_loginTab) {
                this.m_loginTab.SetStatusText("Refreshing Pictures\\Cyberpunk 2077...");
            }
            this.RefreshUI();
            return true;
        }
        return false;
    }

    public func SwitchToTab(tabIdx: Int32) -> Void {
        this.m_activeTab = tabIdx;
        if tabIdx == 0 && IsDefined(this.m_uploadTab) {
            this.m_uploadTab.ResetPreviewCache();
        } else if tabIdx == 1 && IsDefined(this.m_galleryTab) {
            this.m_galleryTab.ResetPreviewCache();
        } else if tabIdx == 3 && IsDefined(this.m_ranksTab) {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                this.m_ranksTab.AutoSelectPageForRank(sys.GetCurrentRank().tier);
            }
        }
        this.RefreshUI();
    }

    public func CompleteLoginSuccess() -> Void {
        this.m_isLoggedIn = true;
        this.m_activeTab = 0;
        if IsDefined(this.m_uploadTab) {
            this.m_uploadTab.ResetPreviewCache();
        }
        this.RefreshUI();
    }

    public func OnPhotoUploaded(pathHash: Uint32) -> Void {
        this.m_shotListsDirty = true;
        let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
        if IsDefined(this.m_galleryTab) && IsDefined(sys) {
            this.m_galleryTab.FocusPhotoByHash(sys, pathHash);
        }
    }

    public func OnPhotoRemovedFromGallery() -> Void {
        this.m_shotListsDirty = true;
        if IsDefined(this.m_uploadTab) {
            this.m_uploadTab.ResetPreviewCache();
        }
    }

    public func SetUploadStatus(text: String, color: HDRColor) -> Void {
        if IsDefined(this.m_uploadTab) {
            this.m_uploadTab.SetStatus(text, color);
        }
    }

    // ------------------------------------------------------------------------
    // LAYOUT SHELL & CREATOR SIDEBAR
    // ------------------------------------------------------------------------

    private func BuildLayout(root: ref<inkCompoundWidget>) -> Void {
        let bg = new inkRectangle();
        bg.SetName(n"Background");
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(new HDRColor(0.09, 0.05, 0.15, 1.0));
        bg.Reparent(root);

        this.m_loginTab = new OCSLoginTabController();
        this.m_loginTab.Build(this, root);

        this.BuildDashboardScreen(root);
    }

    private func BuildDashboardScreen(root: ref<inkCompoundWidget>) -> Void {
        let mainCol = new inkVerticalPanel();
        mainCol.SetName(n"DashboardPanel");
        mainCol.SetAnchor(inkEAnchor.Fill);
        mainCol.SetMargin(new inkMargin(44.0, 16.0, 44.0, 16.0));
        mainCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        mainCol.SetVisible(false);
        mainCol.Reparent(root);
        this.m_dashboardPanel = mainCol;

        // Top Header + Navigation Tabs Row
        let topBar = new inkHorizontalPanel();
        topBar.SetChildMargin(new inkMargin(0.0, 0.0, 24.0, 0.0));
        topBar.Reparent(mainCol);

        let brandCol = new inkVerticalPanel();
        brandCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 4.0));
        brandCol.Reparent(topBar);

        let title = OCSUIFactory.CreateText("ONLY CYBERSKANKS", 54, new HDRColor(1.0, 0.25, 0.66, 1.0));
        title.Reparent(brandCol);

        let accountHolder = OCSUIFactory.CreateText(
            "Account Holder: V  |  NETdir://onlycyberskanks.net",
            26,
            new HDRColor(0.40, 0.95, 1.0, 1.0)
        );
        accountHolder.Reparent(brandCol);
        this.m_accountHolderText = accountHolder;

        // Navigation Buttons Row: UPLOAD | GALLERY | CONTACT | RANKS | INCOME | REQUESTS | LOG OUT
        let navTabs = new inkHorizontalPanel();
        navTabs.SetMargin(new inkMargin(10.0, 10.0, 0.0, 0.0));
        navTabs.SetChildMargin(new inkMargin(0.0, 0.0, 10.0, 0.0));
        navTabs.Reparent(topBar);

        let uploadTab = OCSUIFactory.CreateTabButton(this, "UPLOAD", n"OnTabUpload", 160.0);
        this.m_tabUploadBg = uploadTab.GetWidget(n"Bg") as inkRectangle;
        uploadTab.Reparent(navTabs);

        let galleryTab = OCSUIFactory.CreateTabButton(this, "GALLERY", n"OnTabGallery", 170.0);
        this.m_tabGalleryBg = galleryTab.GetWidget(n"Bg") as inkRectangle;
        galleryTab.Reparent(navTabs);

        let contactTab = OCSUIFactory.CreateTabButton(this, "CONTACT", n"OnTabContact", 210.0);
        this.m_tabContactBg = contactTab.GetWidget(n"Bg") as inkRectangle;
        this.m_tabContactLabel = contactTab.GetWidget(n"Label") as inkText;
        contactTab.Reparent(navTabs);

        let ranksTab = OCSUIFactory.CreateTabButton(this, "RANKS", n"OnTabRanks", 155.0);
        this.m_tabRanksBg = ranksTab.GetWidget(n"Bg") as inkRectangle;
        ranksTab.Reparent(navTabs);

        let incomeTab = OCSUIFactory.CreateTabButton(this, "INCOME", n"OnTabIncome", 165.0);
        this.m_tabIncomeBg = incomeTab.GetWidget(n"Bg") as inkRectangle;
        incomeTab.Reparent(navTabs);

        let whaleRequestsTab = OCSUIFactory.CreateTabButton(this, "REQUESTS", n"OnTabWhaleRequests", 185.0);
        this.m_tabWhaleRequestsBg = whaleRequestsTab.GetWidget(n"Bg") as inkRectangle;
        whaleRequestsTab.Reparent(navTabs);

        let logoutBtn = OCSUIFactory.CreateButton(this, "LOG OUT", n"OnLogout", new HDRColor(0.24, 0.20, 0.36, 1.0), 165.0);
        logoutBtn.Reparent(navTabs);

        // Shared Quick Stats Strip
        let statsText = OCSUIFactory.CreateText("", 34, new HDRColor(1.0, 1.0, 1.0, 1.0));
        statsText.Reparent(mainCol);
        this.m_statsText = statsText;

        // Widescreen 2-Column Body: Main Active Tab (Left) + Persistent Creator Sidebar (Right)
        let contentRow = new inkHorizontalPanel();
        contentRow.SetName(n"ContentRow");
        contentRow.SetChildMargin(new inkMargin(0.0, 0.0, 30.0, 0.0));
        contentRow.Reparent(mainCol);

        let mainStage = new inkVerticalPanel();
        mainStage.SetName(n"MainStage");
        mainStage.Reparent(contentRow);

        // Build all 6 modular tab controllers inside MainStage
        this.m_uploadTab = new OCSUploadTabController();
        this.m_uploadTab.Build(this, mainStage);

        this.m_galleryTab = new OCSGalleryTabController();
        this.m_galleryTab.Build(this, mainStage);

        this.m_contactTab = new OCSContactTabController();
        this.m_contactTab.Build(this, mainStage);

        this.m_ranksTab = new OCSRanksTabController();
        this.m_ranksTab.Build(this, mainStage);

        this.m_incomeTab = new OCSIncomeTabController();
        this.m_incomeTab.Build(this, mainStage);

        this.m_whaleRequestsTab = new OCSWhaleRequestsTabController();
        this.m_whaleRequestsTab.Build(this, mainStage);

        // Build Persistent Right-Hand Creator Sidebar
        this.BuildCreatorSidebar(contentRow);
    }

    private func BuildCreatorSidebar(parent: ref<inkHorizontalPanel>) -> Void {
        let sideOuter = new inkCanvas();
        sideOuter.SetName(n"CreatorSidebarFrame");
        sideOuter.SetSize(new Vector2(640.0, 860.0));
        sideOuter.Reparent(parent);
        this.m_sidebarFrame = sideOuter;

        let sideBorder = new inkRectangle();
        sideBorder.SetAnchor(inkEAnchor.Fill);
        sideBorder.SetTintColor(new HDRColor(0.55, 0.16, 0.48, 0.90));
        sideBorder.Reparent(sideOuter);

        let sideInner = new inkCanvas();
        sideInner.SetAnchor(inkEAnchor.Fill);
        sideInner.SetMargin(new inkMargin(4.0, 4.0, 4.0, 4.0));
        sideInner.Reparent(sideOuter);

        let sideBg = new inkRectangle();
        sideBg.SetAnchor(inkEAnchor.Fill);
        sideBg.SetTintColor(new HDRColor(0.07, 0.04, 0.13, 1.0));
        sideBg.Reparent(sideInner);

        let sideCol = new inkVerticalPanel();
        sideCol.SetAnchor(inkEAnchor.Fill);
        sideCol.SetMargin(new inkMargin(22.0, 18.0, 22.0, 18.0));
        sideCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 12.0));
        sideCol.Reparent(sideInner);

        // 1. Daily Creator Goal
        let dailyHeader = OCSUIFactory.CreateText("DAILY CREATOR GOAL", 30, new HDRColor(1.0, 0.88, 0.35, 1.0));
        dailyHeader.Reparent(sideCol);

        let dailyText = OCSUIFactory.CreateText("", 24, new HDRColor(0.95, 0.96, 1.0, 1.0));
        dailyText.SetWrapping(true, 588.0);
        dailyText.Reparent(sideCol);
        this.m_sideDailyText = dailyText;

        let dailyBarOuter = new inkCanvas();
        dailyBarOuter.SetSize(new Vector2(588.0, 20.0));
        dailyBarOuter.Reparent(sideCol);

        let dailyTrack = new inkRectangle();
        dailyTrack.SetAnchor(inkEAnchor.Fill);
        dailyTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        dailyTrack.Reparent(dailyBarOuter);

        let dailyFill = new inkRectangle();
        dailyFill.SetAnchor(inkEAnchor.TopLeft);
        dailyFill.SetSize(new Vector2(0.0, 20.0));
        dailyFill.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
        dailyFill.Reparent(dailyBarOuter);
        this.m_sideDailyBarFill = dailyFill;

        // 2. Next Rival Target + Visual Rank Progress Bar
        let rivalHeader = OCSUIFactory.CreateText("CHART TARGET & RANK", 30, new HDRColor(1.0, 0.30, 0.68, 1.0));
        rivalHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        rivalHeader.Reparent(sideCol);

        let rivalText = OCSUIFactory.CreateText("", 24, new HDRColor(1.0, 0.88, 0.35, 1.0));
        rivalText.SetWrapping(true, 588.0);
        rivalText.Reparent(sideCol);
        this.m_sideRivalText = rivalText;

        let rankBarLabel = OCSUIFactory.CreateText("", 23, new HDRColor(0.86, 0.92, 1.0, 1.0));
        rankBarLabel.SetWrapping(true, 588.0);
        rankBarLabel.Reparent(sideCol);
        this.m_sideRankBarLabel = rankBarLabel;

        let rankBarOuter = new inkCanvas();
        rankBarOuter.SetSize(new Vector2(588.0, 20.0));
        rankBarOuter.Reparent(sideCol);

        let rankTrack = new inkRectangle();
        rankTrack.SetAnchor(inkEAnchor.Fill);
        rankTrack.SetTintColor(new HDRColor(0.18, 0.16, 0.28, 1.0));
        rankTrack.Reparent(rankBarOuter);

        let rankFill = new inkRectangle();
        rankFill.SetAnchor(inkEAnchor.TopLeft);
        rankFill.SetSize(new Vector2(0.0, 20.0));
        rankFill.SetTintColor(new HDRColor(0.95, 0.22, 0.62, 1.0));
        rankFill.Reparent(rankBarOuter);
        this.m_sideRankBarFill = rankFill;

        // 3. Active Meetup Status
        let meetupHeader = OCSUIFactory.CreateText("ACTIVE MEETUP STATUS", 30, new HDRColor(0.30, 0.98, 0.65, 1.0));
        meetupHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        meetupHeader.Reparent(sideCol);

        let meetupText = OCSUIFactory.CreateText("", 24, new HDRColor(0.92, 0.96, 1.0, 1.0));
        meetupText.SetWrapping(true, 588.0);
        meetupText.Reparent(sideCol);
        this.m_sideMeetupText = meetupText;

        // 3b. Stalker DM Alert (@V_Watch3r)
        let stalkerHeader = OCSUIFactory.CreateText("", 28, new HDRColor(1.0, 0.22, 0.28, 1.0));
        stalkerHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        stalkerHeader.SetVisible(false);
        stalkerHeader.Reparent(sideCol);
        this.m_sideStalkerHeader = stalkerHeader;

        let stalkerText = OCSUIFactory.CreateText("", 23, new HDRColor(1.0, 0.88, 0.88, 1.0));
        stalkerText.SetWrapping(true, 588.0);
        stalkerText.SetVisible(false);
        stalkerText.Reparent(sideCol);
        this.m_sideStalkerText = stalkerText;

        // 4. Live Activity Feed
        let feedHeader = OCSUIFactory.CreateText("LIVE ACTIVITY FEED", 30, new HDRColor(0.40, 0.95, 1.0, 1.0));
        feedHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        feedHeader.Reparent(sideCol);

        let activityContainer = new inkVerticalPanel();
        activityContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 6.0));
        activityContainer.Reparent(sideCol);
        this.m_sideActivityContainer = activityContainer;
    }

    // ------------------------------------------------------------------------
    // NAVIGATION CALLBACKS
    // ------------------------------------------------------------------------

    protected cb func OnTabUpload(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.SwitchToTab(0);
        }
        return true;
    }

    protected cb func OnTabGallery(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.SwitchToTab(1);
        }
        return true;
    }

    protected cb func OnTabContact(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                sys.MarkContactsRead();
            }
            this.SwitchToTab(2);
        }
        return true;
    }

    protected cb func OnTabRanks(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.SwitchToTab(3);
        }
        return true;
    }

    protected cb func OnTabIncome(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.SwitchToTab(4);
        }
        return true;
    }

    protected cb func OnTabWhaleRequests(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.SwitchToTab(5);
        }
        return true;
    }

    protected cb func OnLogout(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_isLoggedIn = false;
            if IsDefined(this.m_loginTab) {
                this.m_loginTab.OnSignedOut();
            }
            this.RefreshUI();
        }
        return true;
    }

    protected cb func OnGalleryReady(widget: wref<inkWidget>) -> Bool {
        let count = IsDefined(this.m_gallery) ? this.m_gallery.GetShotCount() : 0;
        let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);

        if count == 0 {
            if IsDefined(this.m_loginTab) { this.m_loginTab.SyncPhotoIndex(-1, 0); }
            if IsDefined(this.m_uploadTab) { this.m_uploadTab.ResetIndex(); }
            if IsDefined(this.m_galleryTab) { this.m_galleryTab.ResetIndex(); }
        } else if IsDefined(sys) && IsDefined(this.m_loginTab) {
            let savedIdx = this.m_gallery.FindShotIndexByHash(sys.GetProfilePhotoHash());
            this.m_loginTab.SyncPhotoIndex(savedIdx, count);
        }

        this.m_shotListsDirty = true;
        if IsDefined(this.m_loginTab) { this.m_loginTab.ResetPreviewCache(); }
        if IsDefined(this.m_uploadTab) { this.m_uploadTab.ResetPreviewCache(); }
        if IsDefined(this.m_galleryTab) { this.m_galleryTab.ResetPreviewCache(); }

        if IsDefined(this.m_uploadTab) && IsDefined(sys) {
            let unused = this.CollectUnusedShots(sys);
            let unusedCount = ArraySize(unused);
            let capNote = (IsDefined(this.m_gallery) && this.m_gallery.IsFolderCapped())
                ? s" (showing newest \(OCSSettings.GetPhotoSyncLimit(this.m_game)) of \(this.m_gallery.GetTotalFolderCount()) + published)"
                : "";
            if unusedCount > 0 {
                this.m_uploadTab.SetStatusTextOnly(s"Found \(unusedCount) unused Photo Mode capture(s) ready to upload\(capNote).");
            } else if count > 0 {
                this.m_uploadTab.SetStatusTextOnly(s"All Photo Mode captures have already been uploaded\(capNote)! Snap a new photo (N) and hit Refresh.");
            } else {
                this.m_uploadTab.SetStatusTextOnly("No Photo Mode captures found. Snap a photo in Photo Mode (N), then hit Refresh.");
            }
        }

        this.RefreshUI();
        return true;
    }

    // ------------------------------------------------------------------------
    // MASTER UI REFRESH
    // ------------------------------------------------------------------------

    public func RefreshUI() -> Void {
        let sys = OnlyCyberSkanksSystem.GetInstance(this.m_game);
        if !IsDefined(sys) {
            return;
        }
        sys.SimulateRivalActivity();

        if IsDefined(this.m_loginTab) {
            this.m_loginTab.SetVisible(!this.m_isLoggedIn);
        }
        if IsDefined(this.m_dashboardPanel) {
            this.m_dashboardPanel.SetVisible(this.m_isLoggedIn);
        }

        if !this.m_isLoggedIn {
            if IsDefined(this.m_loginTab) {
                this.m_loginTab.Refresh(sys);
            }
            return;
        }

        if IsDefined(this.m_uploadTab) { this.m_uploadTab.SetVisible(this.m_activeTab == 0); }
        if IsDefined(this.m_galleryTab) { this.m_galleryTab.SetVisible(this.m_activeTab == 1); }
        if IsDefined(this.m_contactTab) { this.m_contactTab.SetVisible(this.m_activeTab == 2); }
        if IsDefined(this.m_ranksTab) { this.m_ranksTab.SetVisible(this.m_activeTab == 3); }
        if IsDefined(this.m_incomeTab) { this.m_incomeTab.SetVisible(this.m_activeTab == 4); }
        if IsDefined(this.m_whaleRequestsTab) { this.m_whaleRequestsTab.SetVisible(this.m_activeTab == 5); }

        if IsDefined(this.m_sidebarFrame) {
            this.m_sidebarFrame.SetVisible(this.m_activeTab != 1);
        }

        let inactiveTint = new HDRColor(0.18, 0.18, 0.28, 1.0);
        if IsDefined(this.m_tabUploadBg) {
            this.m_tabUploadBg.SetTintColor(this.m_activeTab == 0 ? new HDRColor(0.62, 0.08, 0.36, 1.0) : inactiveTint);
        }
        if IsDefined(this.m_tabGalleryBg) {
            this.m_tabGalleryBg.SetTintColor(this.m_activeTab == 1 ? new HDRColor(0.12, 0.42, 0.58, 1.0) : inactiveTint);
        }
        let unreadContacts = sys.GetUnreadContactCount();
        if IsDefined(this.m_tabContactLabel) {
            this.m_tabContactLabel.SetText(unreadContacts > 0 ? s"CONTACT (\(unreadContacts))" : "CONTACT");
        }
        if IsDefined(this.m_tabContactBg) {
            if this.m_activeTab == 2 {
                this.m_tabContactBg.SetTintColor(new HDRColor(0.45, 0.14, 0.56, 1.0));
            } else if unreadContacts > 0 {
                this.m_tabContactBg.SetTintColor(new HDRColor(0.74, 0.16, 0.44, 1.0));
            } else {
                this.m_tabContactBg.SetTintColor(inactiveTint);
            }
        }
        if IsDefined(this.m_tabRanksBg) {
            this.m_tabRanksBg.SetTintColor(this.m_activeTab == 3 ? new HDRColor(0.58, 0.42, 0.06, 1.0) : inactiveTint);
        }
        if IsDefined(this.m_tabIncomeBg) {
            this.m_tabIncomeBg.SetTintColor(this.m_activeTab == 4 ? new HDRColor(0.06, 0.46, 0.30, 1.0) : inactiveTint);
        }
        if IsDefined(this.m_tabWhaleRequestsBg) {
            this.m_tabWhaleRequestsBg.SetTintColor(this.m_activeTab == 5 ? new HDRColor(0.62, 0.40, 0.08, 1.0) : inactiveTint);
        }

        // Shared header stats
        let rank = sys.GetCurrentRank();
        let pos = sys.GetLeaderboardPosition();

        if IsDefined(this.m_accountHolderText) {
            let profileNote = "No Avatar Set";
            if IsDefined(this.m_gallery) {
                let savedIdx = this.m_gallery.FindShotIndexByHash(sys.GetProfilePhotoHash());
                if savedIdx >= 0 {
                    let pShot = this.m_gallery.GetShot(savedIdx);
                    if IsDefined(pShot) {
                        profileNote = s"Avatar: \(pShot.displayTitle)";
                    }
                }
            }
            this.m_accountHolderText.SetText(s"Account Holder: V  |  \(profileNote)");
        }

        if IsDefined(this.m_statsText) {
            this.m_statsText.SetText(
                s"Chart: #\(pos)  \(rank.badge) \(rank.title)   |   Subs: \(sys.GetSubscribers())   |   Pending: €$\(sys.GetPendingEddies())   |   Lifetime: €$\(sys.GetTotalEarned())"
            );
        }

        if this.m_activeTab == 0 && IsDefined(this.m_uploadTab) {
            this.m_uploadTab.Refresh(sys);
        } else if this.m_activeTab == 1 && IsDefined(this.m_galleryTab) {
            this.m_galleryTab.Refresh(sys);
        } else if this.m_activeTab == 2 && IsDefined(this.m_contactTab) {
            this.m_contactTab.Refresh(sys);
        } else if this.m_activeTab == 3 && IsDefined(this.m_ranksTab) {
            this.m_ranksTab.Refresh(sys);
        } else if this.m_activeTab == 4 && IsDefined(this.m_incomeTab) {
            this.m_incomeTab.Refresh(sys);
        } else if this.m_activeTab == 5 && IsDefined(this.m_whaleRequestsTab) {
            this.m_whaleRequestsTab.Refresh(sys);
        }

        this.RefreshCreatorSidebar(sys);
    }

    private func RefreshCreatorSidebar(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        // 1. Daily Creator Goal
        let dailyDone = sys.GetDailyUploadsToday();
        let dailyTarget = sys.GetDailyGoalTarget();
        let dailyComplete = sys.IsDailyGoalComplete();
        if IsDefined(this.m_sideDailyText) {
            if dailyComplete {
                this.m_sideDailyText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_sideDailyText.SetText(s"[COMPLETED] \(dailyTarget)/\(dailyTarget) Originals today (+€$\(sys.GetDailyGoalReward()) earned)");
            } else {
                this.m_sideDailyText.SetTintColor(new HDRColor(0.95, 0.96, 1.0, 1.0));
                this.m_sideDailyText.SetText(s"Upload \(dailyTarget) Originals today: \(dailyDone)/\(dailyTarget)  (+€$\(sys.GetDailyGoalReward()) & +25 Subs)");
            }
        }
        if IsDefined(this.m_sideDailyBarFill) {
            let ratio = ClampF(Cast<Float>(dailyDone) / Cast<Float>(Max(1, dailyTarget)), 0.0, 1.0);
            this.m_sideDailyBarFill.SetSize(new Vector2(588.0 * ratio, 20.0));
        }

        // 2. Next Rival Target + Visual Rank Progress Bar
        if IsDefined(this.m_sideRivalText) {
            this.m_sideRivalText.SetText(sys.GetNextRivalSummary());
        }

        let rank = sys.GetCurrentRank();
        if sys.HasNextRank() {
            let nextRank = sys.GetNextRank();
            let subs = sys.GetSubscribers();
            let pctFloat = ClampF(Cast<Float>(subs) / Cast<Float>(Max(1, nextRank.minSubscribers)), 0.0, 1.0);
            let pctInt = Cast<Int32>(pctFloat * 100.0);
            if IsDefined(this.m_sideRankBarLabel) {
                this.m_sideRankBarLabel.SetText(
                    s"Next Rank: \(nextRank.title) — \(subs)/\(nextRank.minSubscribers) subs (\(pctInt)%), \(sys.GetOriginalUploadCount())/\(nextRank.minOriginals) orig"
                );
            }
            if IsDefined(this.m_sideRankBarFill) {
                this.m_sideRankBarFill.SetSize(new Vector2(588.0 * pctFloat, 20.0));
            }
        } else {
            if IsDefined(this.m_sideRankBarLabel) {
                this.m_sideRankBarLabel.SetText(s"MAX RANK ACHIEVED — \(rank.badge) \(rank.title) (100%)");
            }
            if IsDefined(this.m_sideRankBarFill) {
                this.m_sideRankBarFill.SetSize(new Vector2(588.0, 20.0));
            }
        }

        // 3. Active Meetup Status
        if IsDefined(this.m_sideMeetupText) {
            if NABridge.HasBookedMeetup(this.m_game) {
                this.m_sideMeetupText.SetTintColor(new HDRColor(1.0, 0.88, 0.30, 1.0));
                this.m_sideMeetupText.SetText(NABridge.GetBookedMeetupSummary(this.m_game));
            } else {
                let unread = sys.GetUnreadContactCount();
                let unlockedOffers = sys.GetUnlockedOffers();
                let offerCount = ArraySize(unlockedOffers);
                if unread > 0 {
                    this.m_sideMeetupText.SetTintColor(new HDRColor(1.0, 0.35, 0.72, 1.0));
                    this.m_sideMeetupText.SetText(s"\(unread) unread fan meetup DM(s)! Open CONTACT to accept and pin a street spot.");
                } else if offerCount > 0 {
                    this.m_sideMeetupText.SetTintColor(new HDRColor(0.86, 0.94, 1.0, 1.0));
                    this.m_sideMeetupText.SetText(s"\(offerCount) fan meetup request(s) waiting in your CONTACT inbox.");
                } else {
                    this.m_sideMeetupText.SetTintColor(new HDRColor(0.76, 0.80, 0.88, 1.0));
                    this.m_sideMeetupText.SetText(s"No active meetup. Next fan DM expected around \(sys.GetNextContactSubGoal()) subs.");
                }
            }
        }

        // 3b. Stalker DM Alert (@V_Watch3r — hides once defeated at Stage 9+)
        if IsDefined(this.m_sideStalkerHeader) && IsDefined(this.m_sideStalkerText) {
            let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(this.m_game);
            let stStage = (OCSSettings.IsStalkerEnabled(this.m_game) && IsDefined(stalker)) ? stalker.GetStage() : 0;
            if stStage >= 1 && stStage <= 8 {
                this.m_sideStalkerHeader.SetVisible(true);
                this.m_sideStalkerText.SetVisible(true);
                let hCol = new HDRColor(1.0, 0.30, 0.72, 1.0);
                if stStage >= 3 && stStage <= 5 {
                    hCol = new HDRColor(1.0, 0.72, 0.22, 1.0);
                } else if stStage >= 6 && stStage <= 8 {
                    hCol = new HDRColor(1.0, 0.18, 0.24, 1.0);
                }
                this.m_sideStalkerHeader.SetTintColor(hCol);
                this.m_sideStalkerHeader.SetText(stalker.GetStageTitle(stStage));
                this.m_sideStalkerText.SetText(s"\"\(stalker.GetStageMessage(stStage))\"");
            } else {
                this.m_sideStalkerHeader.SetVisible(false);
                this.m_sideStalkerText.SetVisible(false);
            }
        }

        // 4. Live Activity Feed
        if IsDefined(this.m_sideActivityContainer) {
            this.m_sideActivityContainer.RemoveAllChildren();
            let log = sys.GetActivityLog();
            if ArraySize(log) == 0 {
                let empty = OCSUIFactory.CreateText("No activity yet this session — upload a photo to start!", 24, new HDRColor(0.72, 0.76, 0.86, 1.0));
                empty.Reparent(this.m_sideActivityContainer);
            } else {
                for item in log {
                    let line = OCSUIFactory.CreateText(s"> \(item)", 22, new HDRColor(0.88, 0.94, 1.0, 1.0));
                    line.SetWrapping(true, 588.0);
                    line.Reparent(this.m_sideActivityContainer);
                }
            }
        }
    }
}
