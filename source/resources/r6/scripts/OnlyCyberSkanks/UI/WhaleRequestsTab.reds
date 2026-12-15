module OnlyCyberSkanks.UI

import OnlyCyberSkanks.Data.*

public class OCSWhaleRequestsTabController extends inkLogicController {
    private let m_owner: wref<OnlyCyberSkanksPageController>;
    private let m_rootPanel: wref<inkVerticalPanel>;

    private let m_whaleRequestActiveText: wref<inkText>;
    private let m_whaleRequestUploadBtn: wref<inkCanvas>;
    private let m_whaleRequestHistoryHeader: wref<inkText>;
    private let m_whaleRequestHistoryContainer: wref<inkVerticalPanel>;

    public func Build(owner: ref<OnlyCyberSkanksPageController>, parent: ref<inkVerticalPanel>) -> ref<inkVerticalPanel> {
        this.m_owner = owner;

        let page = new inkVerticalPanel();
        page.SetName(n"WhaleRequestPage");
        page.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 18.0));
        page.SetVisible(false);
        page.AttachController(this);
        page.Reparent(parent);
        this.m_rootPanel = page;

        let header = OCSUIFactory.CreateText("WHALE SPICY REQUESTS", 38, new HDRColor(1.0, 0.85, 0.28, 1.0));
        header.Reparent(page);

        let intro = OCSUIFactory.CreateText(
            "View active whale requests and keep a record of the ones you fulfill. Complete an active request with an original SPICY upload using its requested vibe.",
            27,
            new HDRColor(0.88, 0.91, 0.98, 1.0)
        );
        intro.SetWrapping(true, 1820.0);
        intro.Reparent(page);

        let activeHeader = OCSUIFactory.CreateText("ACTIVE REQUEST", 32, new HDRColor(1.0, 0.35, 0.72, 1.0));
        activeHeader.SetMargin(new inkMargin(0.0, 10.0, 0.0, 0.0));
        activeHeader.Reparent(page);

        let activeText = OCSUIFactory.CreateText("", 28, new HDRColor(1.0, 0.90, 0.48, 1.0));
        activeText.SetWrapping(true, 1820.0);
        activeText.Reparent(page);
        this.m_whaleRequestActiveText = activeText;

        let uploadBtn = OCSUIFactory.CreateButton(
            this,
            "GO TO UPLOAD",
            n"OnWhaleRequestGoToUpload",
            new HDRColor(0.54, 0.10, 0.36, 1.0),
            250.0
        );
        uploadBtn.SetVisible(false);
        uploadBtn.Reparent(page);
        this.m_whaleRequestUploadBtn = uploadBtn;

        let historyHeader = OCSUIFactory.CreateText("", 32, new HDRColor(0.40, 0.95, 1.0, 1.0));
        historyHeader.SetMargin(new inkMargin(0.0, 20.0, 0.0, 0.0));
        historyHeader.Reparent(page);
        this.m_whaleRequestHistoryHeader = historyHeader;

        let historyContainer = new inkVerticalPanel();
        historyContainer.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 10.0));
        historyContainer.Reparent(page);
        this.m_whaleRequestHistoryContainer = historyContainer;

        return page;
    }

    public func SetVisible(vis: Bool) -> Void {
        if IsDefined(this.m_rootPanel) {
            this.m_rootPanel.SetVisible(vis);
        }
    }

    protected cb func OnWhaleRequestGoToUpload(evt: ref<inkPointerEvent>) -> Bool {
        if evt.IsAction(n"click") && IsDefined(this.m_owner) {
            this.m_owner.SwitchToTab(0);
        }
        return true;
    }

    public func Refresh(sys: ref<OnlyCyberSkanksSystem>) -> Void {
        if !IsDefined(this.m_owner) {
            return;
        }
        let game = this.m_owner.GetGame();
        let activeReq: WhaleSpicyRequest;
        let hasActiveRequest = sys.GetActiveWhaleSpicyRequest(activeReq);
        if IsDefined(this.m_whaleRequestActiveText) {
            if hasActiveRequest {
                let vibe = CommentPool.GetVibeName(activeReq.requiredVibeIndex);
                let reward = OCSSettings.ScaleEddies(game, activeReq.bonusEddies);
                this.m_whaleRequestActiveText.SetText(
                    s"@\(activeReq.whaleHandle) — \"\(activeReq.dmPrompt)\"  REQUIREMENT: FEED SPICY + [\(vibe)]  |  BONUS: +€$\(reward)"
                );
            } else {
                this.m_whaleRequestActiveText.SetText(
                    "No active whale request. Keep publishing original photos to attract a new request."
                );
            }
        }
        if IsDefined(this.m_whaleRequestUploadBtn) {
            this.m_whaleRequestUploadBtn.SetVisible(hasActiveRequest);
        }

        let historyCount = sys.GetWhaleSpicyRequestHistoryCount();
        if IsDefined(this.m_whaleRequestHistoryHeader) {
            this.m_whaleRequestHistoryHeader.SetText(
                s"COMPLETED REQUESTS — \(historyCount) RECORDED / \(sys.GetCompletedWhaleRequestsCount()) LIFETIME"
            );
        }
        if IsDefined(this.m_whaleRequestHistoryContainer) {
            this.m_whaleRequestHistoryContainer.RemoveAllChildren();
            let index: Int32 = historyCount - 1;
            while index >= 0 {
                let completedReq: WhaleSpicyRequest;
                let payout: Int32 = 0;
                let postId: Int32 = 0;
                if sys.GetCompletedWhaleSpicyRequest(index, completedReq, payout, postId) {
                    let vibe = CommentPool.GetVibeName(completedReq.requiredVibeIndex);
                    let entry = OCSUIFactory.CreateText(
                        s"POST #\(postId)  |  @\(completedReq.whaleHandle)  |  \(vibe)  |  PAID +€$\(payout)",
                        27,
                        new HDRColor(0.88, 0.91, 0.98, 1.0)
                    );
                    entry.SetWrapping(true, 1820.0);
                    entry.Reparent(this.m_whaleRequestHistoryContainer);
                }
                index -= 1;
            }

            if historyCount == 0 {
                let emptyText = OCSUIFactory.CreateText(
                    "No detailed request history yet. New completed requests will be saved here.",
                    26,
                    new HDRColor(0.72, 0.76, 0.86, 1.0)
                );
                emptyText.Reparent(this.m_whaleRequestHistoryContainer);
            }
        }
    }
}
