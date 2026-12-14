module OnlyCyberSkanks.Data

import OnlyCyberSkanks.Integrations.*

public class OCSStalkerMappinData extends MappinScriptData {
    public let spotName: String;
    public let district: String;

    public static func Create(spotName: String, district: String) -> ref<OCSStalkerMappinData> {
        let d = new OCSStalkerMappinData();
        d.spotName = spotName;
        d.district = district;
        return d;
    }
}

public class OCSStalkerMonitorCallback extends DelayCallback {
    private let m_game: GameInstance;
    private let m_seq: Int32;

    public static func Create(game: GameInstance, seq: Int32) -> ref<OCSStalkerMonitorCallback> {
        let cb = new OCSStalkerMonitorCallback();
        cb.m_game = game;
        cb.m_seq = seq;
        return cb;
    }

    public func Call() -> Void {
        let sys = OnlyCyberSkanksStalkerSystem.GetInstance(this.m_game);
        if IsDefined(sys) {
            sys.OnMonitorTick(this.m_seq);
        }
    }
}

public class OCSStalkerAggroCallback extends DelayCallback {
    private let m_game: GameInstance;
    private let m_entityID: EntityID;

    public static func Create(game: GameInstance, entityID: EntityID) -> ref<OCSStalkerAggroCallback> {
        let cb = new OCSStalkerAggroCallback();
        cb.m_game = game;
        cb.m_entityID = entityID;
        return cb;
    }

    public func Call() -> Void {
        let sys = OnlyCyberSkanksStalkerSystem.GetInstance(this.m_game);
        if IsDefined(sys) {
            sys.ForceStalkerHostile(this.m_entityID);
        }
    }
}

public class OCSStalkerDespawnCallback extends DelayCallback {
    private let m_entityID: EntityID;

    public static func Create(entityID: EntityID) -> ref<OCSStalkerDespawnCallback> {
        let cb = new OCSStalkerDespawnCallback();
        cb.m_entityID = entityID;
        return cb;
    }

    public func Call() -> Void {
        if EntityID.IsDefined(this.m_entityID) {
            GameInstance.GetDynamicEntitySystem().DeleteEntity(this.m_entityID);
        }
    }
}

// ============================================================================
// @V_Watch3r — 8-STAGE OBSESSED SUPERFAN NETRUNNER STALKER ARC
// Stages:
//   0 = Inactive
//   1 = 250+ subs   (Sweet mega-tipper, +€$100)
//   2 = 700+ subs   (Too much attention — possessive superfan)
//   3 = 1,400+ subs (Window reflection — OSINT stalking)
//   4 = 2,400+ subs (Unwanted gift — watching V on street cams, +€$175)
//   5 = 3,800+ subs (Subnet breach — knows V's PC & schedule)
//   6 = 5,500+ subs (Following V's meetups from across the street)
//   7 = 7,500+ subs (Full cyberpsycho snap — in V's district)
//   8 = 9,500+ subs (SHOWDOWN — red map/3D marker + Journal/HUD + outdoor ambush)
//   9 = Defeated (+€$1,800 bounty & +450 viral news subscribers)
// ============================================================================

public class OnlyCyberSkanksStalkerSystem extends ScriptableSystem {
    private persistent let m_stage: Int32;
    private persistent let m_showdownPosX: Float;
    private persistent let m_showdownPosY: Float;
    private persistent let m_showdownPosZ: Float;
    private persistent let m_showdownStartGameHour: Int32;
    private persistent let m_ambushOccurred: Bool;
    private persistent let m_lastPhoneNotifiedStage: Int32;
    private persistent let m_lastPhoneRepliedStage: Int32;

    private let m_showdownPos: Vector4;
    private let m_showdownSpotName: String;
    private let m_showdownDistrict: String;
    private let m_stalkerSpawned: Bool;
    private let m_stalkerEntityID: EntityID;
    private let m_spawnElapsed: Float;
    private let m_monitorSeq: Int32;

    private let m_hasMapPin: Bool;
    private let m_mapPinId: NewMappinID;
    private let m_hasGpsPin: Bool;
    private let m_gpsPinId: NewMappinID;
    private let m_hasWorldPin: Bool;
    private let m_worldPinId: NewMappinID;
    private let m_hasLastPos: Bool;
    private let m_lastPos: Vector4;

    private let m_hudPanel: wref<inkCompoundWidget>;
    private let m_hudTitle: wref<inkText>;
    private let m_hudObjective: wref<inkText>;
    private let m_hudMeta: wref<inkText>;

    public static func GetInstance(game: GameInstance) -> ref<OnlyCyberSkanksStalkerSystem> {
        return GameInstance.GetScriptableSystemsContainer(game).Get(n"OnlyCyberSkanks.Data.OnlyCyberSkanksStalkerSystem") as OnlyCyberSkanksStalkerSystem;
    }

    public func GetStage() -> Int32 {
        return this.m_stage;
    }

    public func IsShowdownActive() -> Bool {
        return this.m_stage == 8;
    }

    public func IsDefeated() -> Bool {
        return this.m_stage >= 9;
    }

    public func GetStalkerHandle() -> String {
        return "@V_Watch3r";
    }

    public func GetLastPhoneNotifiedStage() -> Int32 {
        return this.m_lastPhoneNotifiedStage;
    }

    public func SetLastPhoneNotifiedStage(stage: Int32) -> Void {
        if stage > this.m_lastPhoneNotifiedStage {
            this.m_lastPhoneNotifiedStage = stage;
        }
    }

    public func GetLastPhoneRepliedStage() -> Int32 {
        return this.m_lastPhoneRepliedStage;
    }

    public func SetLastPhoneRepliedStage(stage: Int32) -> Void {
        if stage > this.m_lastPhoneRepliedStage {
            this.m_lastPhoneRepliedStage = stage;
        }
    }

    public func GetPhonePreview(stage: Int32) -> String {
        switch stage {
            case 1: return "Dropped an extra €$100 in your tip jar, V...";
            case 2: return "Tell me that last upload was just for me...";
            case 3: return "Recognized the neon reflection in your window...";
            case 4: return "Saw you walk past the street cam 10 mins ago...";
            case 5: return "I scraped your subnet traffic. Stop posting for them.";
            case 6: return "Watched your last VIP meetup from across the street...";
            case 7: return "I'm already in your district, V. One more push...";
            case 8: return "NO MORE SCREENS, V. Meet me out there — or I'll find you.";
            case 9: return "[SIGNAL TERMINATED]";
            default: return "";
        }
    }

    public func GetStageSecondMessage(stage: Int32) -> String {
        switch stage {
            case 1: return "Seriously, best feed on the Net. Don't forget who your #1 fan is.";
            case 2: return "I set up a daemon to ping my optics the millisecond you upload. Never miss a frame.";
            case 3: return "Relax, I didn't tell anyone. It's our little secret, V.";
            case 4: return "Don't bother looking for the camera. I already looped the feed — just you and me.";
            case 5: return "You don't need those other subs. Shut the comments off and just talk to me.";
            case 6: return "Next time you meet some rich gonk on the corner, look up at the rooftops.";
            case 7: return "Don't bother running ICE. I've been mapping your signal for weeks.";
            case 8: return "Clock's ticking, V. Come alone — or I'll crash your next walk myself.";
            default: return "";
        }
    }

    public func GetPlayerReplyText(stage: Int32) -> String {
        switch stage {
            case 1: return "Appreciate the tip, choom. Glad you like the feed.";
            case 2: return "Haha, flattered — just keep it chill, alright?";
            case 3: return "Whoa, back off. Don't track my apartment — that's crossing a line.";
            case 4: return "Keep your eddies and stay off the street cams, freak.";
            case 5: return "Stay the hell out of my subnet or I'll burn your deck.";
            case 6: return "You're following me now? You're one step from a bullet, psycho.";
            case 7: return "Try me. You don't want to meet me in person.";
            case 8: return "You asked for it. Stay right where you are.";
            default: return "";
        }
    }

    public func GetStalkerFollowupText(stage: Int32) -> String {
        switch stage {
            case 1: return "Always, V. You don't know how happy it makes me that you actually replied. Keep posting.";
            case 2: return "Chill? Sure. Just remember who's watching every single pixel.";
            case 3: return "Relax, I'm not some street gonk. I just pay attention to details nobody else notices.";
            case 4: return "You can't return a gift, V. And I like seeing you walk around like you're safe.";
            case 5: return "Try it. I'm already behind seven proxies — and closer to you than you think.";
            case 6: return "Careful, V. I'm not the one who should be worried about what happens in the dark.";
            case 7: return "Oh, I DO want to meet you in person. Soon, V. Very soon.";
            case 8: return "Bring your iron. Let's see if you're as preem offline as you are on camera.";
            default: return "";
        }
    }

    public func GetStageMessage(stage: Int32) -> String {
        switch stage {
            case 1:
                return "Just subbed, V. Your eyes in that last shot? Preem. Dropped an extra €$100 in your tip jar. I'll be watching every single drop.";
            case 2:
                return "I've bought every single post you've dropped, V. Memorized your lighting, your angles, everything. Tell me that last upload was just for me.";
            case 3:
                return "I frame-by-framed your whole gallery. Recognized the neon reflection in your window. Funny how small Night City feels when you know someone's exact floor.";
            case 4:
                return "Just watched you walk past NCPD traffic cam 04 ten minutes ago. Left you a little €$175 'gift' on Only CyberSkanks — you look even better off-camera.";
            case 5:
                return "Why are you replying to those other gonks? They don't see the real you. I scraped your subnet traffic — I know when your PC boots up and when you leave the building.";
            case 6:
                return "I saw you meeting some fan on the street through my Kiroshi zoom. Made my chrome boil, V. They don't deserve to be that close to you. Only I do.";
            case 7:
                return "I'm done sharing you with thousands of strangers, V. My deck is hot, my optics are locked on your feed, and I'm already in your district. One more push and we're meeting face to face.";
            case 8:
                let distLabel = StrLen(this.m_showdownDistrict) > 0 ? s" (\(this.m_showdownDistrict))" : "";
                return s"NO MORE SCREENS, V. I'm waiting for you out on the pier\(distLabel). Come settle this face to face — or I'll track your subnet and find you myself.";
            case 9:
                return "SIGNAL TERMINATED — Obsessed netrunner @V_Watch3r was neutralized in a showdown. N54 viral clip brought +450 subs & €$1,800 bounty.";
            default:
                return "";
        }
    }

    public func GetStageTitle(stage: Int32) -> String {
        switch stage {
            case 1: return "DM from @V_Watch3r [Superfan]";
            case 2: return "Intense DM from @V_Watch3r";
            case 3: return "Strange DM from @V_Watch3r";
            case 4: return "Creepy Gift from @V_Watch3r";
            case 5: return "WARNING: Subnet Breach — @V_Watch3r";
            case 6: return "WARNING: Stalking Report — @V_Watch3r";
            case 7: return "ALERT: Stalker Threat — @V_Watch3r";
            case 8: return "DANGER: STALKER SHOWDOWN — @V_Watch3r";
            case 9: return "CASE CLOSED: @V_Watch3r Neutralized";
            default: return "";
        }
    }

    public func MaybeGenerateStalkerComment(out outComment: PostComment) -> Bool {
        if !OCSSettings.IsStalkerEnabled(this.GetGameInstance()) {
            return false;
        }
        if this.m_stage < 1 || this.m_stage > 8 {
            return false;
        }
        let chance = this.m_stage >= 4 ? 75 : 45;
        if RandRange(0, 100) >= chance {
            return false;
        }
        outComment.author = "V_Watch3r";
        outComment.tipAmount = (this.m_stage == 1 || this.m_stage == 2) ? RandRange(80, 150) : 0;
        switch this.m_stage {
            case 1:
                outComment.body = "Best creator in Night City. Already saved this to my private shard. Tipped extra just for you, V.";
                break;
            case 2:
                outComment.body = "My daemon pinged me in 0.2 seconds when you posted this. Nobody else appreciates your art like I do.";
                break;
            case 3:
                outComment.body = "I noticed the lighting in your apartment changed at 2:14 AM. You look even better when you don't know anyone's watching.";
                break;
            case 4:
                outComment.body = "Loved the jacket you wore outside earlier today. Much better than what these gonks see on screen.";
                break;
            case 5:
                outComment.body = "Stop smiling for these tourists, V. You know who actually sees you. Check your subnet logs.";
                break;
            case 6:
                outComment.body = "Tell your 'VIP fans' to watch their backs. Next meetup you book, I'll be watching from the roof.";
                break;
            case 7:
                outComment.body = "Every upload just makes it worse. I'm two blocks away right now. Almost time to meet offline.";
                break;
            default:
                outComment.body = "Why are you still uploading?! Come face me before I come find you myself.";
                break;
        }
        return true;
    }

    private func ShowHUDNotice(message: String) -> Void {
        let game = this.GetGameInstance();
        let bbSys = GameInstance.GetBlackboardSystem(game);
        if !IsDefined(bbSys) {
            return;
        }
        let bb = bbSys.Get(GetAllBlackboardDefs().UI_Notifications);
        if !IsDefined(bb) {
            return;
        }
        let msg: SimpleScreenMessage;
        msg.isShown = true;
        msg.duration = 6.5;
        msg.message = message;
        bb.SetVariant(GetAllBlackboardDefs().UI_Notifications.WarningMessage, ToVariant(msg), true);
    }

    private func GetCurrentGameHour(game: GameInstance) -> Int32 {
        let timeSys = GameInstance.GetTimeSystem(game);
        if !IsDefined(timeSys) {
            return 0;
        }
        let gt = timeSys.GetGameTime();
        return (GameTime.Days(gt) * 24) + GameTime.Hours(gt);
    }

@if(ModuleExists("NightlyNow.Holo"))
    private static func IsHoloPhoneInstalled() -> Bool {
        return true;
    }

@if(!ModuleExists("NightlyNow.Holo"))
    private static func IsHoloPhoneInstalled() -> Bool {
        return false;
    }

    private static func GetThresholdForStage(stage: Int32) -> Int32 {
        switch stage {
            case 1: return 250;
            case 2: return 700;
            case 3: return 1400;
            case 4: return 2400;
            case 5: return 3800;
            case 6: return 5500;
            case 7: return 7500;
            case 8: return 9500;
            default: return 999999;
        }
    }

    // Called ONLY when V uploads a photo on her PC.
    // Advances at most +1 stage per photo upload, and only after V has replied to the
    // previous stage's Holo-phone text (when NightlyNow.Holo is installed), preventing text spam.
    public func EvaluateProgression(subs: Int32, ocs: ref<OnlyCyberSkanksSystem>) -> String {
        if !OCSSettings.IsStalkerEnabled(this.GetGameInstance()) {
            return "";
        }
        if this.m_stage >= 8 {
            return "";
        }

        // Wait until V has read & replied to the current stage's text on her Holo-phone
        // before another photo upload can unlock the next stalker stage/text.
        if OnlyCyberSkanksStalkerSystem.IsHoloPhoneInstalled() && this.m_stage >= 1 && this.m_lastPhoneRepliedStage < this.m_stage {
            return "";
        }

        let nextStage = this.m_stage + 1;
        if subs < OnlyCyberSkanksStalkerSystem.GetThresholdForStage(nextStage) {
            return "";
        }

        let prevStage = this.m_stage;
        let targetStage = nextStage;
        this.m_stage = targetStage;

        // Stage 1: Sweet superfan tip (+€$100)
        if prevStage < 1 && targetStage >= 1 && IsDefined(ocs) {
            ocs.AddStalkerStageOneTip(100);
        }
        // Stage 4: Unwanted creepy "gift" (+€$175)
        if prevStage < 4 && targetStage >= 4 && IsDefined(ocs) {
            ocs.AddStalkerStageOneTip(175);
        }

        if targetStage == 8 {
            this.StartShowdown(ocs);
            return "STALKER SHOWDOWN: @V_Watch3r challenged you! Check your map & Journal!";
        }

        let banner = s"NEW DM FROM @V_Watch3r (Stage \(targetStage)/8)!";
        if IsDefined(ocs) {
            ocs.PushActivityPublic(s"@V_Watch3r sent a message: \"\(this.GetStageTitle(targetStage))\"");
        }
        if targetStage >= 5 {
            this.ShowHUDNotice(s"Only CyberSkanks: \(this.GetStageTitle(targetStage)) — Check your Holo-phone!");
        }
        return banner;
    }

    private static func GetFixedShowdownPos() -> Vector4 {
        return new Vector4(-2642.8064, -586.6073, 6.0448227, 1.0);
    }

    private func StartShowdown(ocs: ref<OnlyCyberSkanksSystem>) -> Void {
        let game = this.GetGameInstance();
        if this.m_stage >= 9 || !OCSSettings.IsStalkerEnabled(game) {
            return;
        }
        let player = GetPlayer(game);
        let playerPos = IsDefined(player) ? player.GetWorldPosition() : new Vector4(-1390.0, 1273.0, 25.0, 1.0);

        let fixedPos = OnlyCyberSkanksStalkerSystem.GetFixedShowdownPos();
        let fallbackSpot = MeetupSpotPool.FindSpotNear(fixedPos);
        let spotName = "The Pier";
        let spotDistrict = StrLen(fallbackSpot.district) > 0 ? fallbackSpot.district : "Wellsprings";

        this.m_showdownPos = fixedPos;
        this.m_showdownPosX = fixedPos.X;
        this.m_showdownPosY = fixedPos.Y;
        this.m_showdownPosZ = fixedPos.Z;
        this.m_showdownSpotName = spotName;
        this.m_showdownDistrict = spotDistrict;
        this.m_showdownStartGameHour = this.GetCurrentGameHour(game);
        this.m_ambushOccurred = false;
        this.m_stalkerSpawned = false;
        this.m_spawnElapsed = 0.0;
        this.m_hasLastPos = true;
        this.m_lastPos = playerPos;

        this.RegisterShowdownPins(game);
        this.UpdateTrackerHUD();

        if IsDefined(ocs) {
            ocs.PushActivityPublic(s"DANGER: Stalker @V_Watch3r is waiting at \(spotName) (\(spotDistrict))!");
        }
        this.ShowHUDNotice(s"STALKER ALERT: @V_Watch3r is waiting at \(spotName) (\(spotDistrict))! Confront them or risk an ambush!");

        this.m_monitorSeq += 1;
        GameInstance.GetDelaySystem(game).DelayCallback(
            OCSStalkerMonitorCallback.Create(game, this.m_monitorSeq),
            1.5,
            false
        );
    }

    public func OnStalkerDisabled() -> Void {
        this.m_monitorSeq += 1;
        this.ClearShowdownPins();
        if this.m_stalkerSpawned && EntityID.IsDefined(this.m_stalkerEntityID) {
            GameInstance.GetDynamicEntitySystem().DeleteEntity(this.m_stalkerEntityID);
            this.m_stalkerSpawned = false;
        }
        this.UpdateTrackerHUD();
    }

    public func ResetAllProgress() -> Void {
        this.m_stage = 0;
        this.m_showdownPosX = 0.0;
        this.m_showdownPosY = 0.0;
        this.m_showdownPosZ = 0.0;
        this.m_showdownStartGameHour = 0;
        this.m_ambushOccurred = false;
        this.m_lastPhoneNotifiedStage = 0;
        this.m_lastPhoneRepliedStage = 0;
        this.m_showdownSpotName = "";
        this.m_showdownDistrict = "";
        this.m_spawnElapsed = 0.0;
        this.m_hasLastPos = false;
        this.OnStalkerDisabled();
    }

    public func RestoreIfActive(game: GameInstance) -> Void {
        if !OCSSettings.IsStalkerEnabled(game) || this.m_stage != 8 {
            this.ClearShowdownPins();
            this.UpdateTrackerHUD();
            return;
        }
        let fixedPos = OnlyCyberSkanksStalkerSystem.GetFixedShowdownPos();
        this.m_showdownPos = fixedPos;
        this.m_showdownPosX = fixedPos.X;
        this.m_showdownPosY = fixedPos.Y;
        this.m_showdownPosZ = fixedPos.Z;
        let spot = MeetupSpotPool.FindSpotNear(this.m_showdownPos);
        this.m_showdownSpotName = "The Pier";
        this.m_showdownDistrict = StrLen(spot.district) > 0 ? spot.district : "Wellsprings";
        this.m_stalkerSpawned = false;
        this.m_spawnElapsed = 0.0;
        this.m_hasLastPos = false;
        this.RegisterShowdownPins(game);
        this.UpdateTrackerHUD();
        this.m_monitorSeq += 1;
        GameInstance.GetDelaySystem(game).DelayCallback(
            OCSStalkerMonitorCallback.Create(game, this.m_monitorSeq),
            1.5,
            false
        );
    }

    private func ClearShowdownPins() -> Void {
        let mappinSys = GameInstance.GetMappinSystem(this.GetGameInstance());
        if this.m_hasMapPin {
            if IsDefined(mappinSys) { mappinSys.UnregisterMappin(this.m_mapPinId); }
            this.m_hasMapPin = false;
        }
        if this.m_hasGpsPin {
            if IsDefined(mappinSys) { mappinSys.UnregisterMappin(this.m_gpsPinId); }
            this.m_hasGpsPin = false;
        }
        if this.m_hasWorldPin {
            if IsDefined(mappinSys) { mappinSys.UnregisterMappin(this.m_worldPinId); }
            this.m_hasWorldPin = false;
        }
    }

    private func RegisterShowdownPins(game: GameInstance) -> Void {
        this.ClearShowdownPins();
        let mappinSys = GameInstance.GetMappinSystem(game);
        if !IsDefined(mappinSys) {
            return;
        }

        let mapData: MappinData;
        mapData.mappinType = t"Mappins.DropPointStaticMappin";
        mapData.variant = gamedataMappinVariant.ServicePointDropPointVariant;
        mapData.active = true;
        mapData.visibleThroughWalls = true;
        mapData.scriptData = OCSStalkerMappinData.Create(this.m_showdownSpotName, this.m_showdownDistrict);
        this.m_mapPinId = mappinSys.RegisterMappin(mapData, this.m_showdownPos);
        mappinSys.SetMappinActive(this.m_mapPinId, true);
        this.m_hasMapPin = true;

        let player = GetPlayer(game);
        let closeRange = false;
        if IsDefined(player) {
            let pp = player.GetWorldPosition();
            let dx = pp.X - this.m_showdownPos.X;
            let dy = pp.Y - this.m_showdownPos.Y;
            closeRange = SqrtF((dx * dx) + (dy * dy)) <= 30.0;
        }

        if closeRange {
            let worldData: MappinData;
            worldData.mappinType = t"Mappins.DefaultStaticMappin";
            worldData.variant = gamedataMappinVariant.DefaultQuestVariant;
            worldData.active = true;
            worldData.visibleThroughWalls = true;
            worldData.scriptData = OCSStalkerMappinData.Create(this.m_showdownSpotName, this.m_showdownDistrict);
            let markerPos = new Vector4(this.m_showdownPos.X, this.m_showdownPos.Y, this.m_showdownPos.Z + 1.45, 1.0);
            this.m_worldPinId = mappinSys.RegisterMappin(worldData, markerPos);
            mappinSys.SetMappinActive(this.m_worldPinId, true);
            this.m_hasWorldPin = true;
        } else {
            let gpsData: MappinData;
            gpsData.mappinType = t"Mappins.DefaultStaticMappin";
            gpsData.variant = gamedataMappinVariant.CustomPositionVariant;
            gpsData.active = true;
            gpsData.visibleThroughWalls = true;
            gpsData.scriptData = OCSStalkerMappinData.Create(this.m_showdownSpotName, this.m_showdownDistrict);
            this.m_gpsPinId = mappinSys.RegisterMappin(gpsData, this.m_showdownPos);
            mappinSys.SetMappinActive(this.m_gpsPinId, true);
            this.m_hasGpsPin = true;
        }
    }

    private func SnapSpawnPoint(game: GameInstance, player: ref<PlayerPuppet>, pos: Vector4, refZ: Float) -> Vector4 {
        let res = pos;
        res.Z = refZ;
        let navSys = GameInstance.GetAINavigationSystem(game);
        if IsDefined(navSys) && IsDefined(player) {
            let navPt: Vector4;
            let tol = new Vector4(10.0, 10.0, 4.0, 1.0);
            if navSys.IsPointOnNavmesh(player, res, tol, navPt) {
                if navPt.Z >= -30.0 && navPt.Z <= 300.0 && AbsF(navPt.Z - refZ) <= 5.0 {
                    return navPt;
                }
            }
        }
        return res;
    }

    private func SpawnStalkerNPC(game: GameInstance, player: ref<PlayerPuppet>, spawnPos: Vector4, isAmbush: Bool) -> Void {
        if this.m_stage != 8 || !OCSSettings.IsStalkerEnabled(game) {
            return;
        }
        let refZ = isAmbush ? player.GetWorldPosition().Z : spawnPos.Z;
        let safePos = isAmbush ? this.SnapSpawnPoint(game, player, spawnPos, refZ) : spawnPos;
        let spec = new DynamicEntitySpec();
        let recID = t"Character.arasaka_netrunner_netrunner3_ma";
        if !TDBID.IsValid(recID) {
            recID = t"Character.voodoo_netrunner_netrunner2_lexington_ma";
        }
        if !TDBID.IsValid(recID) {
            recID = t"Character.bou_scrappers_grunt1_melee1_fists_ma";
        }
        spec.recordID = recID;
        spec.position = safePos;

        let dir = player.GetWorldPosition() - safePos;
        let yaw = Rad2Deg(AtanF(dir.Y, dir.X)) - 90.0;
        let rot = new EulerAngles(0.0, 0.0, yaw);
        spec.orientation = EulerAngles.ToQuat(rot);

        let entID = GameInstance.GetDynamicEntitySystem().CreateEntity(spec);
        this.m_stalkerEntityID = entID;
        this.m_stalkerSpawned = true;
        this.m_spawnElapsed = 0.0;
        this.ClearShowdownPins();
        this.UpdateTrackerHUD();

        if isAmbush {
            this.m_ambushOccurred = true;
            this.ShowHUDNotice("AMBUSH! @V_Watch3r tracked your subnet signal — FIGHT BACK!");
        } else {
            this.ShowHUDNotice("@V_Watch3r: 'FINALLY — NO MORE SCREENS, V!' — Defeat your stalker!");
        }

        // Trigger hostility after a brief frame so entity finishes attaching
        GameInstance.GetDelaySystem(game).DelayCallback(
            OCSStalkerAggroCallback.Create(game, entID),
            0.75,
            false
        );
    }

    public func ForceStalkerHostile(entityID: EntityID) -> Void {
        let game = this.GetGameInstance();
        let ent = GameInstance.FindEntityByID(game, entityID);
        let npc = ent as NPCPuppet;
        let player = GetPlayer(game);
        if !IsDefined(npc) || !IsDefined(player) || npc.IsDead() {
            return;
        }
        let npcAtt = npc.GetAttitudeAgent();
        let plAtt = player.GetAttitudeAgent();
        if IsDefined(npcAtt) {
            npcAtt.SetAttitudeGroup(n"hostile");
            if IsDefined(plAtt) {
                npcAtt.SetAttitudeTowards(plAtt, EAIAttitude.AIA_Hostile);
            }
        }

        // Buff @V_Watch3r into a tough cyberpsycho Netrunner mini-boss (4.5x HP + 1500 flat HP, +600 Armor, +8 PowerLevel, +35 Hack Resist)
        let statsSys = GameInstance.GetStatsSystem(game);
        let statObjID = Cast<StatsObjectID>(entityID);
        if IsDefined(statsSys) {
            statsSys.AddModifier(statObjID, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Multiplier, 4.5));
            statsSys.AddModifier(statObjID, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Additive, 1500.0));
            statsSys.AddModifier(statObjID, RPGManager.CreateStatModifier(gamedataStatType.Armor, gameStatModifierType.Additive, 600.0));
            statsSys.AddModifier(statObjID, RPGManager.CreateStatModifier(gamedataStatType.PowerLevel, gameStatModifierType.Additive, 8.0));
            statsSys.AddModifier(statObjID, RPGManager.CreateStatModifier(gamedataStatType.HackingResistance, gameStatModifierType.Additive, 35.0));
        }
        let spSys = GameInstance.GetStatPoolsSystem(game);
        if IsDefined(spSys) {
            spSys.RequestSettingStatPoolValue(statObjID, gamedataStatPoolType.Health, 100.0, null, true);
        }
        let stimComp = npc.GetStimReactionComponent();
        if IsDefined(stimComp) {
            let preset = TweakDBInterface.GetReactionPresetRecord(t"ReactionPresets.Ganger_Aggressive");
            if IsDefined(preset) {
                stimComp.SetReactionPreset(preset);
            }
        }
        NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Combat);
        let tracker = npc.GetTargetTrackerComponent();
        if IsDefined(tracker) {
            tracker.AddThreat(player, true, player.GetWorldPosition(), 1.0, 1000.0, true);
        }
        if IsDefined(stimComp) {
            stimComp.TriggerCombat(player);
        }
    }

    private func CompleteShowdownVictory(game: GameInstance) -> Void {
        if this.m_stage >= 9 {
            return;
        }
        this.m_stage = 9;
        this.m_stalkerSpawned = false;
        this.m_monitorSeq += 1;
        this.ClearShowdownPins();
        this.UpdateTrackerHUD();

        let player = GetPlayer(game);
        if IsDefined(player) {
            GameInstance.GetTransactionSystem(game).GiveItem(player, MarketSystem.Money(), 1800);
        }
        let ocs = OnlyCyberSkanksSystem.GetInstance(game);
        if IsDefined(ocs) {
            ocs.RecordStalkerVictory(1800, 450);
        }
        this.ShowHUDNotice("STALKER NEUTRALIZED! @V_Watch3r is down — +€$1,800 bounty & +450 viral subscribers!");

        if EntityID.IsDefined(this.m_stalkerEntityID) {
            GameInstance.GetDelaySystem(game).DelayCallback(
                OCSStalkerDespawnCallback.Create(this.m_stalkerEntityID),
                45.0,
                false
            );
        }
    }

    public func OnMonitorTick(seq: Int32) -> Void {
        if seq != this.m_monitorSeq || this.m_stage != 8 || !OCSSettings.IsStalkerEnabled(this.GetGameInstance()) {
            return;
        }
        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        if !IsDefined(player) {
            GameInstance.GetDelaySystem(game).DelayCallback(OCSStalkerMonitorCallback.Create(game, seq), 2.0, false);
            return;
        }

        // If stalker is currently spawned, monitor for defeat
        if this.m_stalkerSpawned {
            this.m_spawnElapsed += 1.0;
            let ent = GameInstance.FindEntityByID(game, this.m_stalkerEntityID);
            let puppet = ent as ScriptedPuppet;
            let defeated = false;
            if IsDefined(puppet) {
                if puppet.IsDead() || ScriptedPuppet.IsUnconscious(puppet) || ScriptedPuppet.IsDefeated(puppet) {
                    defeated = true;
                } else {
                    let sp = GameInstance.GetStatPoolsSystem(game);
                    if IsDefined(sp) && sp.HasStatPoolValueReachedMin(Cast<StatsObjectID>(this.m_stalkerEntityID), gamedataStatPoolType.Health) {
                        defeated = true;
                    }
                }
            } else if this.m_spawnElapsed > 5.0 {
                // Entity despawned/lost (e.g. V fled far away) — restore marker so V can still finish the showdown
                this.m_stalkerSpawned = false;
                this.RegisterShowdownPins(game);
                this.UpdateTrackerHUD();
                GameInstance.GetDelaySystem(game).DelayCallback(OCSStalkerMonitorCallback.Create(game, seq), 1.5, false);
                return;
            }

            if defeated {
                this.CompleteShowdownVictory(game);
                return;
            }

            GameInstance.GetDelaySystem(game).DelayCallback(OCSStalkerMonitorCallback.Create(game, seq), 1.0, false);
            return;
        }

        let playerPos = player.GetWorldPosition();
        let dx = playerPos.X - this.m_showdownPos.X;
        let dy = playerPos.Y - this.m_showdownPos.Y;
        let dist2D = SqrtF((dx * dx) + (dy * dy));
        let inVehicle = VehicleComponent.IsMountedToVehicle(game, player.GetEntityID());

        // Restore red pins if V fast-traveled
        if this.m_hasLastPos && !inVehicle {
            if Vector4.Distance(playerPos, this.m_lastPos) >= 45.0 {
                this.RegisterShowdownPins(game);
            }
        }
        this.m_hasLastPos = true;
        this.m_lastPos = playerPos;
        this.UpdateTrackerHUD();

        // Trigger A: V walked up to the red confrontation marker (< 32m)
        if dist2D <= 32.0 && !inVehicle && !NABridge.IsMeetActive(game) {
            this.SpawnStalkerNPC(game, player, this.m_showdownPos, false);
            GameInstance.GetDelaySystem(game).DelayCallback(OCSStalkerMonitorCallback.Create(game, seq), 1.0, false);
            return;
        }

        // Trigger B: Ignored too long (>= 4 in-game hours) -> Ambush V outdoors on foot!
        let hoursElapsed = this.GetCurrentGameHour(game) - this.m_showdownStartGameHour;
        if !this.m_ambushOccurred && hoursElapsed >= 4 && !inVehicle && !player.IsInCombat() && !NABridge.IsMeetActive(game) {
            let fwd = player.GetWorldForward();
            fwd.Z = 0.0;
            if Vector4.LengthSquared(fwd) > 0.01 {
                fwd = Vector4.Normalize(fwd);
            } else {
                fwd = new Vector4(1.0, 0.0, 0.0, 0.0);
            }
            let ambushPos = new Vector4(
                playerPos.X + (fwd.X * 18.0),
                playerPos.Y + (fwd.Y * 18.0),
                playerPos.Z,
                1.0
            );
            // Verify ambush spot is on outdoor NavMesh before spawning
            let navSys = GameInstance.GetAINavigationSystem(game);
            if IsDefined(navSys) {
                let navPt: Vector4;
                if navSys.IsPointOnNavmesh(player, ambushPos, new Vector4(6.0, 6.0, 3.0, 1.0), navPt) {
                    this.SpawnStalkerNPC(game, player, navPt, true);
                    GameInstance.GetDelaySystem(game).DelayCallback(OCSStalkerMonitorCallback.Create(game, seq), 1.0, false);
                    return;
                }
            }
        }

        GameInstance.GetDelaySystem(game).DelayCallback(OCSStalkerMonitorCallback.Create(game, seq), 1.5, false);
    }

    // ------------------------------------------------------------------------
    // HUD TRACKER & QUEST JOURNAL CARD FOR STALKER SHOWDOWN
    // ------------------------------------------------------------------------

    public func GetJournalDetails(out outTitle: String, out outObj: String, out outMeta: String) -> Bool {
        if !OCSSettings.IsStalkerEnabled(this.GetGameInstance()) || this.m_stage != 8 {
            return false;
        }
        outTitle = "STALKER SHOWDOWN: @V_Watch3r";
        if this.m_stalkerSpawned {
            outObj = "Neutralize your obsessed netrunner stalker @V_Watch3r!";
            outMeta = "COMBAT ACTIVE  |  Reward: +€$1,800 & +450 Viral Subs";
        } else {
            let player = GetPlayer(this.GetGameInstance());
            let distPart = "";
            if IsDefined(player) {
                let d = Cast<Int32>(Vector4.Distance(player.GetWorldPosition(), this.m_showdownPos));
                distPart = s"  |  \(d)m away";
            }
            outObj = s"Confront @V_Watch3r at \(this.m_showdownSpotName) (\(this.m_showdownDistrict)) — or risk an ambush.";
            outMeta = s"Reward: +€$1,800 & +450 Viral Subs\(distPart)";
        }
        return true;
    }

    public func AttachTrackerHUD(root: ref<inkCompoundWidget>) -> Void {
        if !IsDefined(root) {
            return;
        }
        if IsDefined(this.m_hudPanel) {
            root.RemoveChild(this.m_hudPanel);
            this.m_hudPanel = null;
        }

        let panel = new inkCanvas();
        panel.SetName(n"OCS_StalkerTrackerHUD");
        panel.SetAnchor(inkEAnchor.TopRight);
        panel.SetAnchorPoint(new Vector2(1.0, 0.0));
        panel.SetMargin(new inkMargin(0.0, 718.0, 64.0, 0.0));
        panel.SetSize(new Vector2(560.0, 144.0));
        panel.SetVisible(false);

        let bg = new inkRectangle();
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(new HDRColor(0.10, 0.02, 0.03, 0.88));
        bg.Reparent(panel);

        let accent = new inkRectangle();
        accent.SetAnchor(inkEAnchor.TopLeft);
        accent.SetSize(new Vector2(560.0, 4.0));
        accent.SetTintColor(new HDRColor(1.0, 0.14, 0.20, 1.0));
        accent.Reparent(panel);

        let col = new inkVerticalPanel();
        col.SetAnchor(inkEAnchor.Fill);
        col.SetMargin(new inkMargin(16.0, 12.0, 16.0, 10.0));
        col.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 4.0));
        col.Reparent(panel);

        let title = new inkText();
        title.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        title.SetFontStyle(n"Semi-Bold");
        title.SetFontSize(26);
        title.SetTintColor(new HDRColor(1.0, 0.22, 0.26, 1.0));
        title.SetWrapping(true, 528.0);
        title.Reparent(col);

        let obj = new inkText();
        obj.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        obj.SetFontStyle(n"Medium");
        obj.SetFontSize(22);
        obj.SetTintColor(new HDRColor(0.98, 0.94, 0.94, 1.0));
        obj.SetWrapping(true, 528.0);
        obj.Reparent(col);

        let meta = new inkText();
        meta.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        meta.SetFontStyle(n"Medium");
        meta.SetFontSize(20);
        meta.SetTintColor(new HDRColor(1.0, 0.82, 0.30, 1.0));
        meta.SetWrapping(true, 528.0);
        meta.Reparent(col);

        panel.Reparent(root);
        this.m_hudPanel = panel;
        this.m_hudTitle = title;
        this.m_hudObjective = obj;
        this.m_hudMeta = meta;
        this.UpdateTrackerHUD();
    }

    public func DetachTrackerHUD() -> Void {
        if IsDefined(this.m_hudPanel) {
            this.m_hudPanel.SetVisible(false);
        }
        this.m_hudPanel = null;
        this.m_hudTitle = null;
        this.m_hudObjective = null;
        this.m_hudMeta = null;
    }

    public func UpdateTrackerHUD() -> Void {
        if !IsDefined(this.m_hudPanel) {
            return;
        }
        let t = "";
        let o = "";
        let m = "";
        if this.GetJournalDetails(t, o, m) {
            let hasMeetup = NABridge.HasBookedMeetup(this.GetGameInstance());
            let topMargin = hasMeetup ? 718.0 : 560.0;
            this.m_hudPanel.SetMargin(new inkMargin(0.0, topMargin, 64.0, 0.0));
            this.m_hudPanel.SetVisible(true);
            if IsDefined(this.m_hudTitle) { this.m_hudTitle.SetText(t); }
            if IsDefined(this.m_hudObjective) { this.m_hudObjective.SetText(o); }
            if IsDefined(this.m_hudMeta) { this.m_hudMeta.SetText(m); }
        } else {
            this.m_hudPanel.SetVisible(false);
        }
    }

    public func BuildJournalCard(root: ref<inkCompoundWidget>) -> Void {
        if !IsDefined(root) {
            return;
        }
        let t = "";
        let o = "";
        let m = "";
        if !this.GetJournalDetails(t, o, m) {
            return;
        }

        let hasMeetup = NABridge.HasBookedMeetup(this.GetGameInstance());
        let journalTop = hasMeetup ? 330.0 : 145.0;
        let card = new inkCanvas();
        card.SetName(n"OCS_StalkerJournalCard");
        card.SetAnchor(inkEAnchor.TopRight);
        card.SetAnchorPoint(new Vector2(1.0, 0.0));
        card.SetMargin(new inkMargin(0.0, journalTop, 95.0, 0.0));
        card.SetSize(new Vector2(680.0, 170.0));

        let bg = new inkRectangle();
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(new HDRColor(0.12, 0.02, 0.04, 0.95));
        bg.Reparent(card);

        let topBar = new inkRectangle();
        topBar.SetAnchor(inkEAnchor.TopLeft);
        topBar.SetSize(new Vector2(680.0, 5.0));
        topBar.SetTintColor(new HDRColor(1.0, 0.14, 0.20, 1.0));
        topBar.Reparent(card);

        let col = new inkVerticalPanel();
        col.SetAnchor(inkEAnchor.Fill);
        col.SetMargin(new inkMargin(22.0, 16.0, 22.0, 14.0));
        col.SetChildMargin(new inkMargin(0.0, 0.0, 0.0, 6.0));
        col.Reparent(card);

        let tag = new inkText();
        tag.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        tag.SetFontStyle(n"Semi-Bold");
        tag.SetFontSize(22);
        tag.SetTintColor(new HDRColor(1.0, 0.82, 0.30, 1.0));
        tag.SetText("DANGER  //  ONLY CYBERSKANKS STALKER");
        tag.Reparent(col);

        let title = new inkText();
        title.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        title.SetFontStyle(n"Semi-Bold");
        title.SetFontSize(30);
        title.SetTintColor(new HDRColor(1.0, 0.22, 0.26, 1.0));
        title.SetWrapping(true, 636.0);
        title.SetText(t);
        title.Reparent(col);

        let obj = new inkText();
        obj.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        obj.SetFontStyle(n"Medium");
        obj.SetFontSize(24);
        obj.SetTintColor(new HDRColor(0.98, 0.94, 0.94, 1.0));
        obj.SetWrapping(true, 636.0);
        obj.SetText(o);
        obj.Reparent(col);

        let meta = new inkText();
        meta.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        meta.SetFontStyle(n"Medium");
        meta.SetFontSize(22);
        meta.SetTintColor(new HDRColor(1.0, 0.82, 0.30, 1.0));
        meta.SetWrapping(true, 636.0);
        meta.SetText(m);
        meta.Reparent(col);

        card.Reparent(root);
    }

    private func OnDetach() -> Void {
        this.m_monitorSeq += 1;
        this.ClearShowdownPins();
        this.DetachTrackerHUD();
    }
}

// ============================================================================
// CRIMSON RED MAPPIN, HUD TRACKER, AND QUEST JOURNAL HOOKS FOR STALKER SHOWDOWN
// ============================================================================

@wrapMethod(BaseWorldMapMappinController)
protected func UpdateIcon() -> Void {
    wrappedMethod();
    let mappin: wref<IMappin> = this.GetMappin();
    if IsDefined(mappin) && IsDefined(mappin.GetScriptData() as OCSStalkerMappinData) {
        inkImageRef.SetTexturePart(this.iconWidget, MappinUIUtils.MappinToTexturePart(gamedataMappinVariant.QuestGiverVariant));
        let icon: wref<inkWidget> = inkWidgetRef.Get(this.iconWidget);
        if IsDefined(icon) {
            icon.UnbindProperty(n"tintColor");
            icon.SetTintColor(new HDRColor(1.0, 0.12, 0.18, 1.0));
        }
    }
}

@wrapMethod(GameplayMappinController)
private func UpdateIcon() -> Void {
    wrappedMethod();
    let mappin: wref<IMappin> = this.GetMappin();
    if IsDefined(mappin) && IsDefined(mappin.GetScriptData() as OCSStalkerMappinData) {
        inkImageRef.SetTexturePart(this.iconWidget, MappinUIUtils.MappinToTexturePart(gamedataMappinVariant.QuestGiverVariant));
        let icon: wref<inkWidget> = inkWidgetRef.Get(this.iconWidget);
        if IsDefined(icon) {
            icon.UnbindProperty(n"tintColor");
            icon.SetTintColor(new HDRColor(1.0, 0.12, 0.18, 1.0));
        }
    }
}

@wrapMethod(QuestMappinController)
protected func UpdateIcon() -> Void {
    wrappedMethod();
    let mappin: wref<IMappin> = this.GetMappin();
    if IsDefined(mappin) && IsDefined(mappin.GetScriptData() as OCSStalkerMappinData) {
        inkImageRef.SetTexturePart(this.iconWidget, MappinUIUtils.MappinToTexturePart(gamedataMappinVariant.QuestGiverVariant));
        let icon: wref<inkWidget> = inkWidgetRef.Get(this.iconWidget);
        if IsDefined(icon) {
            icon.UnbindProperty(n"tintColor");
            icon.SetTintColor(new HDRColor(1.0, 0.12, 0.18, 1.0));
        }
    }
}

@wrapMethod(WorldMapTooltipController)
public func SetData(const data: script_ref<WorldMapTooltipData>, menu: ref<WorldMapMenuGameController>) -> Void {
    wrappedMethod(data, menu);
    let mappin: wref<IMappin> = Deref(data).mappin;
    if !IsDefined(mappin) {
        return;
    }
    let sd: ref<OCSStalkerMappinData> = mappin.GetScriptData() as OCSStalkerMappinData;
    if IsDefined(sd) {
        inkTextRef.SetText(this.m_titleText, "STALKER SHOWDOWN: @V_Watch3r");
        inkWidgetRef.SetVisible(this.m_descText, true);
        inkTextRef.SetText(
            this.m_descText,
            s"Your obsessed netrunner fan @V_Watch3r is waiting at \(sd.spotName) (\(sd.district)). Go armed and take them down (+€$1,800 bounty & +450 viral subs)."
        );
        inkWidgetRef.SetVisible(this.m_lineBreak, true);
    }
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnInitialize() -> Bool {
    let result = wrappedMethod();
    let player = this.GetPlayerControlledObject() as PlayerPuppet;
    let root = this.GetRootWidget() as inkCompoundWidget;
    if IsDefined(player) && IsDefined(root) {
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(player.GetGame());
        if IsDefined(stalker) {
            stalker.AttachTrackerHUD(root);
            stalker.RestoreIfActive(player.GetGame());
        }
    }
    return result;
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnUninitialize() -> Bool {
    let player = this.GetPlayerControlledObject() as PlayerPuppet;
    if IsDefined(player) {
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(player.GetGame());
        if IsDefined(stalker) {
            stalker.DetachTrackerHUD();
        }
    }
    return wrappedMethod();
}

@wrapMethod(questLogGameController)
protected cb func OnInitialize() -> Bool {
    let result = wrappedMethod();
    let player = this.GetPlayerControlledObject() as PlayerPuppet;
    let root = this.GetRootWidget() as inkCompoundWidget;
    if IsDefined(player) && IsDefined(root) {
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(player.GetGame());
        if IsDefined(stalker) && stalker.IsShowdownActive() {
            stalker.BuildJournalCard(root);
        }
    }
    return result;
}
