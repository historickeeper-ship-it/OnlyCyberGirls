module OnlyCyberSkanks.UI

import OnlyCyberSkanks.Data.*

public class OCSLoginTabController extends inkLogicController {
    private let m_owner: wref<OnlyCyberSkanksPageController>;
    private let m_rootPanel: wref<inkVerticalPanel>;

    private let m_passwordEntered: Bool;
    private let m_loginPhotoIndex: Int32;
    private let m_lastLoginPreviewHash: Uint32;
    private let m_hasLoadedLoginPreview: Bool;

    private let m_loginSubtitleText: wref<inkText>;
    private let m_loginPhotoHeader: wref<inkText>;
    private let m_loginPhotoNavRow: wref<inkHorizontalPanel>;
    private let m_loginPreviewImage: wref<inkImage>;
    private let m_loginPreviewPlaceholder: wref<inkText>;
    private let m_loginPhotoTitleText: wref<inkText>;
    private let m_loginPasswordText: wref<inkText>;
    private let m_loginStatusText: wref<inkText>;
    private let m_loginSubmitLabel: wref<inkText>;

    public func Build(owner: ref<OnlyCyberSkanksPageController>, root: ref<inkCompoundWidget>) -> ref<inkVerticalPanel> {
        this.m_owner = owner;
        this.m_passwordEntered = false;
        this.m_loginPhotoIndex = 0;
        this.m_lastLoginPreviewHash = 0u;
        this.m_hasLoadedLoginPreview = false;

        let loginCol = new inkVerticalPanel();
        loginCol.SetName(n"LoginPanel");
        loginCol.SetAnchor(inkEAnchor.Fill);
        loginCol.SetMargin(new inkMargin(70.0, 40.0, 70.0, 40.0));
        loginCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 22.0));
        loginCol.AttachController(this);
        loginCol.Reparent(root);
        this.m_rootPanel = loginCol;

        let title = OCSUIFactory.CreateText("ONLY CYBERSKANKS  —  CREATOR LOGIN", 70, new HDRColor(1.0, 0.25, 0.66, 1.0));
        title.Reparent(loginCol);

        let subtitle = OCSUIFactory.CreateText(
            "NETdir://onlycyberskanks.net  |  Upload your Account Holder photo and sign in as V",
            34,
            new HDRColor(0.40, 0.95, 1.0, 1.0)
        );
        subtitle.Reparent(loginCol);
        this.m_loginSubtitleText = subtitle;

        let bodyRow = new inkHorizontalPanel();
        bodyRow.SetName(n"LoginBodyRow");
        bodyRow.SetChildMargin(new inkMargin(0.0, 0.0, 56.0, 0.0));
        bodyRow.Reparent(loginCol);

        // Left: Account Holder Profile Photo Picker
        let photoCol = new inkVerticalPanel();
        photoCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 18.0));
        photoCol.Reparent(bodyRow);

        let photoHeader = OCSUIFactory.CreateText("1. ACCOUNT HOLDER PHOTO", 38, new HDRColor(1.0, 0.88, 0.35, 1.0));
        photoHeader.Reparent(photoCol);
        this.m_loginPhotoHeader = photoHeader;

        let previewOuter = new inkCanvas();
        previewOuter.SetName(n"LoginPhotoFrame");
        previewOuter.SetSize(new Vector2(1060.0, 596.0));
        previewOuter.Reparent(photoCol);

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
        previewImg.SetName(n"LoginPreviewImage");
        previewImg.SetAnchor(inkEAnchor.Fill);
        previewImg.SetFitToContent(false);
        previewImg.SetVisible(false);
        previewImg.Reparent(previewInner);
        this.m_loginPreviewImage = previewImg;

        let placeholder = OCSUIFactory.CreateText("Scanning Pictures\\Cyberpunk 2077...", 32, new HDRColor(0.85, 0.85, 0.92, 1.0));
        placeholder.SetAnchor(inkEAnchor.Centered);
        placeholder.SetAnchorPoint(new Vector2(0.5, 0.5));
        placeholder.Reparent(previewInner);
        this.m_loginPreviewPlaceholder = placeholder;

        let photoTitle = OCSUIFactory.CreateText("Loading Photo Mode Gallery...", 32, new HDRColor(1.0, 1.0, 1.0, 1.0));
        photoTitle.Reparent(photoCol);
        this.m_loginPhotoTitleText = photoTitle;

        let photoNavRow = new inkHorizontalPanel();
        photoNavRow.SetChildMargin(new inkMargin(0.0, 0.0, 18.0, 0.0));
        photoNavRow.Reparent(photoCol);
        this.m_loginPhotoNavRow = photoNavRow;

        let prevProfileBtn = OCSUIFactory.CreateButton(this, "< Prev Photo", n"OnLoginPrevPhoto", new HDRColor(0.22, 0.22, 0.34, 1.0), 270.0);
        prevProfileBtn.Reparent(photoNavRow);

        let nextProfileBtn = OCSUIFactory.CreateButton(this, "Next Photo >", n"OnLoginNextPhoto", new HDRColor(0.22, 0.22, 0.34, 1.0), 270.0);
        nextProfileBtn.Reparent(photoNavRow);

        let refreshProfileBtn = OCSUIFactory.CreateButton(this, "Refresh", n"OnLoginRefresh", new HDRColor(0.14, 0.34, 0.50, 1.0), 230.0);
        refreshProfileBtn.Reparent(photoNavRow);

        // Right: Credentials Form
        let formCol = new inkVerticalPanel();
        formCol.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 22.0));
        formCol.Reparent(bodyRow);

        let credHeader = OCSUIFactory.CreateText("2. CREATOR CREDENTIALS", 38, new HDRColor(0.40, 0.95, 1.0, 1.0));
        credHeader.Reparent(formCol);

        let userLabel = OCSUIFactory.CreateText("USERNAME", 30, new HDRColor(0.85, 0.88, 0.95, 1.0));
        userLabel.Reparent(formCol);

        let userBox = new inkCanvas();
        userBox.SetSize(new Vector2(720.0, 82.0));
        userBox.Reparent(formCol);

        let userBorder = new inkRectangle();
        userBorder.SetAnchor(inkEAnchor.Fill);
        userBorder.SetTintColor(new HDRColor(0.35, 0.88, 0.98, 1.0));
        userBorder.Reparent(userBox);

        let userFill = new inkRectangle();
        userFill.SetAnchor(inkEAnchor.Fill);
        userFill.SetMargin(new inkMargin(4.0, 4.0, 4.0, 4.0));
        userFill.SetTintColor(new HDRColor(0.12, 0.09, 0.20, 1.0));
        userFill.Reparent(userBox);

        let userValue = OCSUIFactory.CreateText("V", 42, new HDRColor(1.0, 1.0, 1.0, 1.0));
        userValue.SetAnchor(inkEAnchor.CenterLeft);
        userValue.SetAnchorPoint(new Vector2(0.0, 0.5));
        userValue.SetMargin(new inkMargin(28.0, 0.0, 0.0, 0.0));
        userValue.Reparent(userBox);

        let passLabel = OCSUIFactory.CreateText("PASSWORD (CLICK BOX OR BUTTON TO ENTER)", 30, new HDRColor(0.85, 0.88, 0.95, 1.0));
        passLabel.Reparent(formCol);

        let passBox = new inkCanvas();
        passBox.SetSize(new Vector2(720.0, 82.0));
        passBox.SetInteractive(true);
        passBox.RegisterToCallback(n"OnRelease", this, n"OnEnterFakePassword");
        passBox.Reparent(formCol);

        let passBorder = new inkRectangle();
        passBorder.SetAnchor(inkEAnchor.Fill);
        passBorder.SetTintColor(new HDRColor(0.95, 0.20, 0.58, 1.0));
        passBorder.Reparent(passBox);

        let passFill = new inkRectangle();
        passFill.SetAnchor(inkEAnchor.Fill);
        passFill.SetMargin(new inkMargin(4.0, 4.0, 4.0, 4.0));
        passFill.SetTintColor(new HDRColor(0.12, 0.09, 0.20, 1.0));
        passFill.Reparent(passBox);

        let passValue = OCSUIFactory.CreateText("[ Click here to enter password ]", 34, new HDRColor(0.75, 0.78, 0.88, 1.0));
        passValue.SetAnchor(inkEAnchor.CenterLeft);
        passValue.SetAnchorPoint(new Vector2(0.0, 0.5));
        passValue.SetMargin(new inkMargin(28.0, 0.0, 0.0, 0.0));
        passValue.Reparent(passBox);
        this.m_loginPasswordText = passValue;

        let loginBtnRow = new inkHorizontalPanel();
        loginBtnRow.SetChildMargin(new inkMargin(0.0, 0.0, 22.0, 0.0));
        loginBtnRow.Reparent(formCol);

        let typePassBtn = OCSUIFactory.CreateButton(this, "ENTER PASSWORD", n"OnEnterFakePassword", new HDRColor(0.32, 0.16, 0.50, 1.0), 340.0);
        typePassBtn.Reparent(loginBtnRow);

        let submitBtn = new inkCanvas();
        submitBtn.SetSize(new Vector2(360.0, 68.0));
        submitBtn.SetInteractive(true);
        submitBtn.RegisterToCallback(n"OnRelease", this, n"OnCompleteLogin");

        let submitBg = new inkRectangle();
        submitBg.SetAnchor(inkEAnchor.Fill);
        submitBg.SetTintColor(new HDRColor(0.62, 0.08, 0.36, 1.0));
        submitBg.Reparent(submitBtn);

        let submitTxt = OCSUIFactory.CreateText("SIGN IN AS V", 32, new HDRColor(1.0, 1.0, 1.0, 1.0));
        submitTxt.SetAnchor(inkEAnchor.Centered);
        submitTxt.SetAnchorPoint(new Vector2(0.5, 0.5));
        submitTxt.Reparent(submitBtn);
        this.m_loginSubmitLabel = submitTxt;

        submitBtn.Reparent(loginBtnRow);

        let loginStatus = OCSUIFactory.CreateText(
            "Select a Photo Mode capture of V, click ENTER PASSWORD, then SIGN IN.",
            32,
            new HDRColor(0.95, 0.95, 1.0, 1.0)
        );
        loginStatus.Reparent(loginCol);
        this.m_loginStatusText = loginStatus;

        return loginCol;
    }

    public func SetVisible(vis: Bool) -> Void {
        if IsDefined(this.m_rootPanel) {
            this.m_rootPanel.SetVisible(vis);
        }
    }

    public func SetStatusText(text: String) -> Void {
        if IsDefined(this.m_loginStatusText) {
            this.m_loginStatusText.SetText(text);
        }
    }

    public func ResetPreviewCache() -> Void {
        this.m_hasLoadedLoginPreview = false;
        this.m_lastLoginPreviewHash = 0u;
    }

    public func SyncPhotoIndex(savedIdx: Int32, totalCount: Int32) -> Void {
        if totalCount == 0 {
            this.m_loginPhotoIndex = 0;
        } else if savedIdx >= 0 {
            this.m_loginPhotoIndex = savedIdx;
        } else if this.m_loginPhotoIndex >= totalCount {
            this.m_loginPhotoIndex = 0;
        }
    }

    public func OnSignedOut() -> Void {
        this.m_passwordEntered = false;
        this.m_hasLoadedLoginPreview = false;
        this.m_lastLoginPreviewHash = 0u;

        if IsDefined(this.m_loginPasswordText) {
            this.m_loginPasswordText.SetTintColor(new HDRColor(0.75, 0.78, 0.88, 1.0));
            this.m_loginPasswordText.SetText("[ Click here to enter password ]");
        }
        if IsDefined(this.m_loginStatusText) {
            this.m_loginStatusText.SetTintColor(new HDRColor(0.95, 0.95, 1.0, 1.0));
            this.m_loginStatusText.SetText("Signed out. Enter your password to sign back in as V.");
        }
    }

    protected cb func OnLoginPrevPhoto(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let gallery = this.m_owner.GetGallery();
            if IsDefined(gallery) {
                let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
                if IsDefined(sys) && sys.HasAccount() && sys.GetProfilePhotoHash() != 0u {
                    return true;
                }
                let count = gallery.GetShotCount();
                if count > 0 {
                    this.m_loginPhotoIndex = (this.m_loginPhotoIndex - 1 + count) % count;
                    this.m_owner.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnLoginNextPhoto(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            let gallery = this.m_owner.GetGallery();
            if IsDefined(gallery) {
                let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
                if IsDefined(sys) && sys.HasAccount() && sys.GetProfilePhotoHash() != 0u {
                    return true;
                }
                let count = gallery.GetShotCount();
                if count > 0 {
                    this.m_loginPhotoIndex = (this.m_loginPhotoIndex + 1) % count;
                    this.m_owner.RefreshUI();
                }
            }
        }
        return true;
    }

    protected cb func OnLoginRefresh(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            this.m_owner.RequestGalleryRefresh();
        }
        return true;
    }

    protected cb func OnEnterFakePassword(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") {
            this.m_passwordEntered = true;
            if IsDefined(this.m_loginPasswordText) {
                this.m_loginPasswordText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_loginPasswordText.SetText("* * * * * * * * * * * *");
            }
            if IsDefined(this.m_loginStatusText) {
                this.m_loginStatusText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                this.m_loginStatusText.SetText("Password entered  —  Neural Key verified for V. Click SIGN IN to continue.");
            }
        }
        return true;
    }

    protected cb func OnCompleteLogin(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            if !this.m_passwordEntered {
                this.m_passwordEntered = true;
                if IsDefined(this.m_loginPasswordText) {
                    this.m_loginPasswordText.SetTintColor(new HDRColor(0.30, 0.98, 0.65, 1.0));
                    this.m_loginPasswordText.SetText("* * * * * * * * * * * *");
                }
            }

            let sys = OnlyCyberSkanksSystem.GetInstance(this.m_owner.GetGame());
            let gallery = this.m_owner.GetGallery();
            let shot = IsDefined(gallery) ? gallery.GetShot(this.m_loginPhotoIndex) : null;
            let profileHash: Uint32 = IsDefined(shot) ? shot.pathHash : 0u;

            if IsDefined(sys) {
                sys.CompleteLogin(profileHash);
            }

            this.m_owner.CompleteLoginSuccess();
        }
        return true;
    }

    public func Refresh(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if !IsDefined(this.m_owner) {
            return;
        }
        let gallery = this.m_owner.GetGallery();
        let returning = sys.HasAccount();
        let hasLockedProfile = returning && sys.GetProfilePhotoHash() != 0u;

        if IsDefined(this.m_loginPhotoNavRow) {
            this.m_loginPhotoNavRow.SetVisible(!hasLockedProfile);
        }
        if IsDefined(this.m_loginPhotoHeader) {
            this.m_loginPhotoHeader.SetText(hasLockedProfile ? "ACCOUNT HOLDER: V" : "1. ACCOUNT HOLDER PHOTO");
        }
        let loginRank = sys.GetCurrentRank();
        if IsDefined(this.m_loginSubtitleText) {
            if returning {
                this.m_loginSubtitleText.SetText(
                    s"Welcome back, V!  |  Current Rank: \(loginRank.badge) \(loginRank.title)  (\(sys.GetSubscribers()) subs)"
                );
            } else {
                this.m_loginSubtitleText.SetText(
                    "NETdir://onlycyberskanks.net  |  Upload your Account Holder photo and sign in as V"
                );
            }
        }
        if IsDefined(this.m_loginStatusText) && hasLockedProfile && !this.m_passwordEntered {
            this.m_loginStatusText.SetText("Click ENTER PASSWORD, then SIGN IN AS V to continue.");
        }
        if IsDefined(this.m_loginSubmitLabel) {
            this.m_loginSubmitLabel.SetText(returning ? "SIGN IN AS V" : "CREATE ACCOUNT");
        }

        let count = IsDefined(gallery) ? gallery.GetShotCount() : 0;
        let isLoading = IsDefined(gallery) && gallery.IsLoading();

        if isLoading && count == 0 {
            if IsDefined(this.m_loginPreviewImage) {
                this.m_loginPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_loginPreviewPlaceholder) {
                this.m_loginPreviewPlaceholder.SetVisible(true);
                this.m_loginPreviewPlaceholder.SetText("Scanning Pictures\\Cyberpunk 2077...");
            }
            if IsDefined(this.m_loginPhotoTitleText) {
                this.m_loginPhotoTitleText.SetText("Loading Photo Mode Gallery...");
            }
            return;
        }

        if count == 0 {
            if IsDefined(this.m_loginPreviewImage) {
                this.m_loginPreviewImage.SetVisible(false);
            }
            if IsDefined(this.m_loginPreviewPlaceholder) {
                this.m_loginPreviewPlaceholder.SetVisible(true);
                this.m_loginPreviewPlaceholder.SetText("No Photo Mode shots found");
            }
            if IsDefined(this.m_loginPhotoTitleText) {
                this.m_loginPhotoTitleText.SetText("Snap a selfie in Photo Mode (N), then hit Refresh (or Sign In anyway).");
            }
            return;
        }

        if hasLockedProfile {
            let savedIdx = gallery.FindShotIndexByHash(sys.GetProfilePhotoHash());
            if savedIdx >= 0 {
                this.m_loginPhotoIndex = savedIdx;
            }
        }

        let shot = gallery.GetShot(this.m_loginPhotoIndex);
        if !IsDefined(shot) {
            return;
        }

        if IsDefined(this.m_loginPreviewPlaceholder) {
            this.m_loginPreviewPlaceholder.SetVisible(false);
        }
        if IsDefined(this.m_loginPreviewImage) {
            this.m_loginPreviewImage.SetVisible(true);
            if !this.m_hasLoadedLoginPreview || this.m_lastLoginPreviewHash != shot.pathHash {
                gallery.LoadPreview(this.m_loginPreviewImage, shot);
                this.m_lastLoginPreviewHash = shot.pathHash;
                this.m_hasLoadedLoginPreview = true;
            }
        }

        if IsDefined(this.m_loginPhotoTitleText) {
            if hasLockedProfile {
                this.m_loginPhotoTitleText.SetText(s"Verified Profile Photo: \(shot.displayTitle)");
            } else {
                this.m_loginPhotoTitleText.SetText(
                    s"Profile Photo [\(this.m_loginPhotoIndex + 1)/\(count)]: \(shot.displayTitle)"
                );
            }
        }
    }
}
