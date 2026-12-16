module OnlyCyberGirls.Data

// Bridge to Cyberpunk 2077 2.2+'s native Photo Mode Gallery / SmartFrame API.
// Isolates all native inkISystemRequestsHandler / GameScreenshotInfo calls in
// one file so any future game patch signature changes only need updating here.
//
// Large-directory safeguards:
//   - O(N log N) iterative bottom-up merge sort (no O(N^2) hitch on thousands of PNGs)
//   - Keeps newest 500 captures + ALL previously uploaded / avatar captures so
//     Gallery & Avatar never disappear even in 5,000+ screenshot folders
//   - Avoids overlapping RequestGameScreenshotsForLoad() scans
//   - Reuses session cache without re-scanning disk until the user clicks Refresh
//
// Native API references (Cyberpunk 2077 2.2+):
//   - inkISystemRequestsHandler / GameScreenshotInfo
//   - cyberpunk\UI\fullscreen\codex\gallery\gallery.swift
public class PhotoGalleryBridge {
    private let m_game: GameInstance;
    private let m_requestsHandler: wref<inkISystemRequestsHandler>;
    private let m_eventWidget: wref<inkWidget>;
    private let m_readyCallback: CName;
    private let m_shots: array<ref<PhotoModeShot>>;
    private let m_totalFolderCount: Int32;
    private let m_isLoading: Bool;
    private let m_isLoaded: Bool;
    private let m_isRegistered: Bool;

    public static func GetMaxRecentShots() -> Int32 {
        return 500;
    }

    public func Initialize(
        game: GameInstance,
        handler: wref<inkISystemRequestsHandler>,
        eventWidget: wref<inkWidget>,
        readyCallback: CName,
        opt scanIfEmpty: Bool
    ) -> Bool {
        this.m_game = game;
        this.m_requestsHandler = handler;
        this.m_eventWidget = eventWidget;
        this.m_readyCallback = readyCallback;
        this.m_isLoading = false;
        this.m_isLoaded = false;
        this.m_totalFolderCount = 0;

        // Seed immediately from session cache so reopening any PC is instant with zero disk I/O
        let sys = OnlyCyberGirlsSystem.GetInstance(game);
        if IsDefined(sys) {
            let cached = sys.GetCachedShots();
            if ArraySize(cached) > 0 {
                this.m_shots = cached;
                this.m_totalFolderCount = ArraySize(cached);
                this.m_isLoaded = true;
            }
        }

        if !IsDefined(this.m_requestsHandler) {
            return false;
        }

        if !this.m_isRegistered {
            this.m_requestsHandler.RegisterToCallback(n"OnScreenshotsForLoadReady", this, n"OnScreenshotsReady");
            this.m_isRegistered = true;
        }

        // Only scan disk if the session cache is empty and caller requested an immediate scan
        if scanIfEmpty && !this.m_isLoaded {
            return this.RequestScreenshots();
        }
        return true;
    }

    public func SetEventTarget(eventWidget: wref<inkWidget>, readyCallback: CName) -> Void {
        this.m_eventWidget = eventWidget;
        this.m_readyCallback = readyCallback;
    }

    public func ClearEventTarget() -> Void {
        this.m_eventWidget = null;
        this.m_readyCallback = n"";
    }

    public func Shutdown() -> Void {
        if IsDefined(this.m_requestsHandler) {
            this.m_requestsHandler.CancelGameScreenshotRequests();
            if this.m_isRegistered {
                this.m_requestsHandler.UnregisterFromCallback(n"OnScreenshotsForLoadReady", this, n"OnScreenshotsReady");
            }
        }
        this.m_isRegistered = false;
        this.m_isLoading = false;
        this.m_requestsHandler = null;
        this.m_eventWidget = null;
        ArrayClear(this.m_shots);
    }

    public func RequestScreenshots() -> Bool {
        if !IsDefined(this.m_requestsHandler) {
            return false;
        }
        // Prevent stacking overlapping disk scans on very large screenshot folders
        if this.m_isLoading {
            return false;
        }

        this.m_isLoading = true;
        this.m_requestsHandler.RequestGameScreenshotsForLoad();
        return true;
    }

    public func LoadPreview(target: wref<inkImage>, shot: ref<PhotoModeShot>) -> Bool {
        if !IsDefined(this.m_requestsHandler) || !IsDefined(target) || !IsDefined(shot) {
            return false;
        }
        if shot.screenshotIndex < 0 {
            return false;
        }

        this.m_requestsHandler.CancelGameScreenshotRequests();
        this.m_requestsHandler.RequestGameScreenshot(shot.screenshotIndex, target);
        return true;
    }

    public func IsLoading() -> Bool {
        return this.m_isLoading;
    }

    public func IsLoaded() -> Bool {
        return this.m_isLoaded;
    }

    public func HasHandler() -> Bool {
        return IsDefined(this.m_requestsHandler);
    }

    public func GetShots() -> array<ref<PhotoModeShot>> {
        return this.m_shots;
    }

    public func GetShotCount() -> Int32 {
        return ArraySize(this.m_shots);
    }

    public func GetTotalFolderCount() -> Int32 {
        return this.m_totalFolderCount;
    }

    public func IsFolderCapped() -> Bool {
        return this.m_totalFolderCount > ArraySize(this.m_shots);
    }

    public func GetShot(index: Int32) -> ref<PhotoModeShot> {
        if index < 0 || index >= ArraySize(this.m_shots) {
            return null;
        }
        return this.m_shots[index];
    }

    public func FindShotIndexByHash(pathHash: Uint32) -> Int32 {
        if pathHash == 0u {
            return -1;
        }
        let count = ArraySize(this.m_shots);
        let i: Int32 = 0;
        while i < count {
            if this.m_shots[i].pathHash == pathHash {
                return i;
            }
            i += 1;
        }
        return -1;
    }

    protected cb func OnScreenshotsReady(screenshots: array<GameScreenshotInfo>) -> Bool {
        this.m_isLoading = false;
        this.m_isLoaded = true;
        ArrayClear(this.m_shots);

        let count = ArraySize(screenshots);
        this.m_totalFolderCount = count;

        if count > 0 {
            // 1. Build parallel index + creationDate arrays (no object allocations during sort)
            let order: array<Int32>;
            let dates: array<Uint64>;
            ArrayResize(order, count);
            ArrayResize(dates, count);
            let i: Int32 = 0;
            while i < count {
                order[i] = i;
                dates[i] = screenshots[i].creationDate;
                i += 1;
            }

            // 2. O(N log N) iterative bottom-up merge sort (newest creationDate first)
            order = this.MergeSortIndicesDesc(order, dates);

            // 3. Keep the newest MAX_RECENT_SHOTS plus any already-uploaded or avatar shots
            //    so Gallery & Avatar always stay intact even in 5,000+ photo folders.
            let sys = OnlyCyberGirlsSystem.GetInstance(this.m_game);
            let hasSys = IsDefined(sys);
            let avatarHash: Uint32 = hasSys ? sys.GetProfilePhotoHash() : 0u;
            let maxRecent = OCSSettings.GetPhotoSyncLimit(this.m_game);

            let k: Int32 = 0;
            while k < count {
                let origIdx = order[k];
                let info = screenshots[origIdx];
                let keep = (k < maxRecent)
                    || (avatarHash != 0u && info.pathHash == avatarHash)
                    || (hasSys && sys.HasUploadedShot(info.pathHash));

                if keep {
                    let shot = PhotoModeShot.FromScreenshotInfo(info, origIdx);
                    ArrayPush(this.m_shots, shot);
                }
                k += 1;
            }

            // Update session cache so reopening any PC is instant
            if hasSys {
                sys.SetCachedShots(this.m_shots);
            }
        } else {
            let sys = OnlyCyberGirlsSystem.GetInstance(this.m_game);
            if IsDefined(sys) {
                sys.SetCachedShots(this.m_shots);
            }
        }

        if IsDefined(this.m_eventWidget) && IsNameValid(this.m_readyCallback) {
            this.m_eventWidget.CallCustomCallback(this.m_readyCallback);
        }

        return true;
    }

    // Iterative bottom-up merge sort on index array by creationDate descending: O(N log N), no recursion.
    private func MergeSortIndicesDesc(order: array<Int32>, dates: array<Uint64>) -> array<Int32> {
        let n = ArraySize(order);
        if n <= 1 {
            return order;
        }

        let temp: array<Int32>;
        ArrayResize(temp, n);

        let width: Int32 = 1;
        while width < n {
            let left: Int32 = 0;
            while left < n {
                let mid = Min(left + width, n);
                let right = Min(left + (width * 2), n);

                let i = left;
                let j = mid;
                let dst = left;

                while i < mid && j < right {
                    let idxL = order[i];
                    let idxR = order[j];
                    if dates[idxL] >= dates[idxR] {
                        temp[dst] = idxL;
                        i += 1;
                    } else {
                        temp[dst] = idxR;
                        j += 1;
                    }
                    dst += 1;
                }

                while i < mid {
                    temp[dst] = order[i];
                    i += 1;
                    dst += 1;
                }

                while j < right {
                    temp[dst] = order[j];
                    j += 1;
                    dst += 1;
                }

                let copyIdx = left;
                while copyIdx < right {
                    order[copyIdx] = temp[copyIdx];
                    copyIdx += 1;
                }

                left += width * 2;
            }
            width *= 2;
        }
        return order;
    }
}
