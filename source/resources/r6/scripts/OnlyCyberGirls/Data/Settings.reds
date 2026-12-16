module OnlyCyberGirls.Data

import OnlyCyberGirls.Integrations.*

@if(ModuleExists("RedscriptConfigFramework"))
import RedscriptConfigFramework.*

// ============================================================================
// ONLY CYBERGIRLS — SETTINGS & REDSCRIPT CONFIGURATION FRAMEWORK (RCF)
// Compiles cleanly whether or not RedscriptConfigFramework (Nexus #30726)
// is installed. When RCF is installed, opens under F8 -> Only CyberGirls.
// ============================================================================

public class OCSSettings {
    public static func GetPhotoSyncLimit(game: GameInstance) -> Int32 {
        let sys = OnlyCyberGirlsSettingsSystem.GetInstance(game);
        if IsDefined(sys) {
            return sys.GetPhotoSyncLimit();
        }
        return 500;
    }

    // 0 = Easy (1.5x), 1 = Normal (1.0x), 2 = Medium (0.75x), 3 = Hard (0.5x)
    public static func GetEconomyMode(game: GameInstance) -> Int32 {
        let sys = OnlyCyberGirlsSettingsSystem.GetInstance(game);
        if IsDefined(sys) {
            return sys.GetEconomyMode();
        }
        return 1;
    }

    public static func GetEconomyMultiplierPct(game: GameInstance) -> Int32 {
        let mode = OCSSettings.GetEconomyMode(game);
        switch mode {
            case 0: return 150;
            case 1: return 100;
            case 2: return 75;
            case 3: return 50;
            default: return 100;
        }
    }

    public static func ScaleEddies(game: GameInstance, amount: Int32) -> Int32 {
        if amount <= 0 {
            return 0;
        }
        let mult = OCSSettings.GetEconomyMultiplierPct(game);
        let scaled = (amount * mult) / 100;
        return Max(1, scaled);
    }

    public static func IsStalkerEnabled(game: GameInstance) -> Bool {
        let sys = OnlyCyberGirlsSettingsSystem.GetInstance(game);
        if IsDefined(sys) {
            return sys.IsStalkerEnabled();
        }
        return true;
    }
}

@if(ModuleExists("RedscriptConfigFramework"))
public class OCS_RCFProvider extends DVRCF_Provider {
    private let m_gi: GameInstance;
    private let m_sys: wref<OnlyCyberGirlsSettingsSystem>;

    public func Init(gi: GameInstance, sys: ref<OnlyCyberGirlsSettingsSystem>) -> Void {
        this.m_gi = gi;
        this.m_sys = sys;
    }

    public func BuildSchema() -> ref<DVRCF_Schema> {
        let b = DVRCF_SchemaBuilder.New("Only CyberGirls");

        b.Tab("General & Gameplay");

        b.Section("Photo Mode Gallery");
        b.Slider("photoSyncLimit", "Pictures to Sync", 200.0, 1000.0, 100.0, true)
            .Tip("Max newest Photo Mode screenshots synced to the browser (200 to 1000). Already-uploaded Gallery photos and your Avatar are always kept. Click Refresh in-game after changing.");

        b.Section("Economy");
        let econOptions: array<String>;
        ArrayPush(econOptions, "Easy (1.5x Cash)");
        ArrayPush(econOptions, "Normal (1.0x Cash)");
        ArrayPush(econOptions, "Medium (0.75x Cash)");
        ArrayPush(econOptions, "Hard (0.5x Cash)");
        b.Dropdown("economyMode", "Economy Difficulty", econOptions)
            .Tip("Adjusts Only CyberGirls photo payouts, tips, daily goals, rank milestones, and collab rewards.");

        b.Section("Stalker Arc");
        b.Toggle("stalkerEnabled", "Enable @V_Watch3r Stalker")
            .Tip("Turns the 8-stage @V_Watch3r stalker arc (Holo-phone texts, creepy photo comments, and street showdown/ambush) ON or OFF.");

        b.Section("Reset & Maintenance");
        b.Button("btnResetProgress", "Reset Mod Progress")
            .Tip("Resets all Only CyberGirls progress on this save back to the beginning (subscribers, ranks, uploaded gallery history, rivals, meetups, and @V_Watch3r stalker arc).");

        return b.Build();
    }

    public func GetBool(key: String) -> Bool {
        if !IsDefined(this.m_sys) {
            return true;
        }
        if Equals(key, "stalkerEnabled") {
            return this.m_sys.IsStalkerEnabled();
        }
        return false;
    }

    public func SetBool(key: String, value: Bool) -> Void {
        if !IsDefined(this.m_sys) {
            return;
        }
        if Equals(key, "stalkerEnabled") {
            this.m_sys.SetStalkerEnabled(value);
        }
    }

    public func GetInt(key: String) -> Int32 {
        if !IsDefined(this.m_sys) {
            return 0;
        }
        if Equals(key, "photoSyncLimit") {
            return this.m_sys.GetPhotoSyncLimit();
        }
        if Equals(key, "economyMode") {
            return this.m_sys.GetEconomyMode();
        }
        return 0;
    }

    public func SetInt(key: String, value: Int32) -> Void {
        if !IsDefined(this.m_sys) {
            return;
        }
        if Equals(key, "photoSyncLimit") {
            this.m_sys.SetPhotoSyncLimit(value);
        } else if Equals(key, "economyMode") {
            this.m_sys.SetEconomyMode(value);
        }
    }

    public func ResetKey(key: String) -> Void {
        if !IsDefined(this.m_sys) {
            return;
        }
        if Equals(key, "photoSyncLimit") {
            this.m_sys.SetPhotoSyncLimit(500);
        } else if Equals(key, "economyMode") {
            this.m_sys.SetEconomyMode(1);
        } else if Equals(key, "stalkerEnabled") {
            this.m_sys.SetStalkerEnabled(true);
        }
    }

    public func OnButton(key: String) -> Void {
        if Equals(key, "btnResetProgress") && IsDefined(this.m_sys) {
            this.m_sys.ExecuteFullModReset();
        }
    }

    public func OnSettingsRestored() -> Void {
        if IsDefined(this.m_sys) {
            this.m_sys.ApplySettingsSideEffects();
        }
    }

    public func OnSave() -> Void {
        if IsDefined(this.m_sys) {
            this.m_sys.ApplySettingsSideEffects();
        }
    }
}

public class OnlyCyberGirlsSettingsSystem extends ScriptableSystem {
    private persistent let m_initialized: Bool;
    private persistent let m_photoSyncLimit: Int32;
    private persistent let m_economyMode: Int32;
    private persistent let m_stalkerEnabled: Bool;

@if(ModuleExists("RedscriptConfigFramework"))
    public let m_rcfProvider: ref<OCS_RCFProvider>;

    public static func GetInstance(game: GameInstance) -> ref<OnlyCyberGirlsSettingsSystem> {
        return GameInstance.GetScriptableSystemsContainer(game).Get(n"OnlyCyberGirls.Data.OnlyCyberGirlsSettingsSystem") as OnlyCyberGirlsSettingsSystem;
    }

    private func EnsureDefaults() -> Void {
        if !this.m_initialized {
            this.m_initialized = true;
            this.m_photoSyncLimit = 500;
            this.m_economyMode = 1;
            this.m_stalkerEnabled = true;
        }
        if this.m_photoSyncLimit < 200 || this.m_photoSyncLimit > 1000 {
            this.m_photoSyncLimit = Clamp(this.m_photoSyncLimit, 200, 1000);
        }
        if this.m_economyMode < 0 || this.m_economyMode > 3 {
            this.m_economyMode = 1;
        }
    }

    private func OnAttach() -> Void {
        this.EnsureDefaults();
        this.RegisterRCFCallback();
    }

@if(ModuleExists("RedscriptConfigFramework"))
    private func RegisterRCFCallback() -> Void {
        GameInstance.GetCallbackSystem()
            .RegisterCallback(n"Session/Ready", this, n"OnSessionReady")
            .SetLifetime(CallbackLifetime.Forever);
    }

@if(!ModuleExists("RedscriptConfigFramework"))
    private func RegisterRCFCallback() -> Void {
    }

@if(ModuleExists("RedscriptConfigFramework"))
    private cb func OnSessionReady(event: ref<GameSessionEvent>) -> Void {
        this.EnsureDefaults();
        let gi = this.GetGameInstance();
        if !IsDefined(this.m_rcfProvider) {
            this.m_rcfProvider = new OCS_RCFProvider();
            this.m_rcfProvider.Init(gi, this);
            DVRCF.Register(
                gi,
                "OnlyCyberGirls",
                "Only CyberGirls",
                "Photo sync limit, economy difficulty, @V_Watch3r stalker toggle, and progress reset.",
                this.m_rcfProvider
            );
        }
        this.ApplySettingsSideEffects();
    }

    public func GetPhotoSyncLimit() -> Int32 {
        this.EnsureDefaults();
        return this.m_photoSyncLimit;
    }

    public func SetPhotoSyncLimit(limit: Int32) -> Void {
        this.EnsureDefaults();
        let snapped = Clamp(((limit + 50) / 100) * 100, 200, 1000);
        if snapped != this.m_photoSyncLimit {
            this.m_photoSyncLimit = snapped;
            let ocs = OnlyCyberGirlsSystem.GetInstance(this.GetGameInstance());
            if IsDefined(ocs) {
                ocs.ClearCachedShots();
            }
        }
    }

    public func GetEconomyMode() -> Int32 {
        this.EnsureDefaults();
        return this.m_economyMode;
    }

    public func SetEconomyMode(mode: Int32) -> Void {
        this.EnsureDefaults();
        this.m_economyMode = Clamp(mode, 0, 3);
    }

    public func IsStalkerEnabled() -> Bool {
        this.EnsureDefaults();
        return this.m_stalkerEnabled;
    }

    public func SetStalkerEnabled(enabled: Bool) -> Void {
        this.EnsureDefaults();
        this.m_stalkerEnabled = enabled;
        this.ApplySettingsSideEffects();
    }

    public func ApplySettingsSideEffects() -> Void {
        let gi = this.GetGameInstance();
        let stalker = OnlyCyberGirlsStalkerSystem.GetInstance(gi);
        if IsDefined(stalker) {
            if !this.m_stalkerEnabled {
                stalker.OnStalkerDisabled();
            } else if stalker.IsShowdownActive() {
                stalker.RestoreIfActive(gi);
            }
        }
    }

    public func ExecuteFullModReset() -> Void {
        let gi = this.GetGameInstance();
        NABridge.CancelMeetup(gi);

        let stalker = OnlyCyberGirlsStalkerSystem.GetInstance(gi);
        if IsDefined(stalker) {
            stalker.ResetAllProgress();
        }

        let ocs = OnlyCyberGirlsSystem.GetInstance(gi);
        if IsDefined(ocs) {
            ocs.ResetAllProgress();
        }

        let bbSys = GameInstance.GetBlackboardSystem(gi);
        if IsDefined(bbSys) {
            let bb = bbSys.Get(GetAllBlackboardDefs().UI_Notifications);
            if IsDefined(bb) {
                let msg: SimpleScreenMessage;
                msg.isShown = true;
                msg.duration = 6.0;
                msg.message = "Only CyberGirls: All creator & stalker progress has been reset to the beginning!";
                bb.SetVariant(GetAllBlackboardDefs().UI_Notifications.WarningMessage, ToVariant(msg), true);
            }
        }
    }
}
