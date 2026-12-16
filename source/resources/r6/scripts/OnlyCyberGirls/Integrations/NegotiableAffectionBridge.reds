module OnlyCyberGirls.Integrations

import OnlyCyberGirls.Data.*

@if(ModuleExists("NegotiableAffection"))
import Codeware.*

@if(ModuleExists("NegotiableAffection"))
import NegotiableAffection.*

// Optional integration bridge between Only CyberGirls and Negotiable Affection.
// Compiles cleanly whether or not Negotiable Affection is installed.
public class NABridge {
@if(ModuleExists("NegotiableAffection"))
    public static func IsInstalled() -> Bool {
        return true;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func IsInstalled() -> Bool {
        return false;
    }

    public static func GetPayoutBonusPct(rankTier: Int32, leaderboardPos: Int32) -> Int32 {
        let baseBonus: Int32 = 0;
        switch rankTier {
            case 2:  baseBonus = 5;  break;
            case 3:  baseBonus = 10; break;
            case 4:  baseBonus = 15; break;
            case 5:  baseBonus = 20; break;
            case 6:  baseBonus = 25; break;
            case 7:  baseBonus = 32; break;
            case 8:  baseBonus = 38; break;
            case 9:  baseBonus = 44; break;
            case 10: baseBonus = 50; break;
            default: baseBonus = 0;  break;
        }
        if leaderboardPos == 1 && rankTier >= 2 {
            baseBonus += 10;
        }
        return baseBonus;
    }

    public static func GetClientDemandBonusPct(rankTier: Int32) -> Int32 {
        switch rankTier {
            case 2:  return 8;
            case 3:  return 16;
            case 4:  return 25;
            case 5:  return 35;
            case 6:  return 48;
            case 7:  return 62;
            case 8:  return 75;
            case 9:  return 88;
            case 10: return 100;
            default: return 0;
        }
    }

    public static func GetSatisfactionBonus(rankTier: Int32) -> Int32 {
        switch rankTier {
            case 2:  return 1;
            case 3:  return 2;
            case 4:  return 3;
            case 5:  return 4;
            case 6:  return 6;
            case 7:  return 8;
            case 8:  return 10;
            case 9:  return 11;
            case 10: return 12;
            default: return 0;
        }
    }

    // Tuned to NA's native BedCred pace (12 BC points = 1 level; 1 good Street shift = ~3 BC points).
    // Total across all 10 creator ranks: +19 BC points (~1.6 BedCred levels over a full 55-upload career).
    public static func GetRankUpBedCredReward(rankTier: Int32) -> Int32 {
        switch rankTier {
            case 2:  return 1;
            case 3:  return 1;
            case 4:  return 1;
            case 5:  return 2;
            case 6:  return 2;
            case 7:  return 2;
            case 8:  return 3;
            case 9:  return 3;
            case 10: return 4;
            default: return 0;
        }
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetBedCredLevel(game: GameInstance) -> Int32 {
        let data = NA_DataSystem.GetInstance(game);
        if IsDefined(data) {
            return data.GetBedCredLevel();
        }
        return 0;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetBedCredLevel(game: GameInstance) -> Int32 {
        return 0;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetBedCredProgress(game: GameInstance) -> Int32 {
        let data = NA_DataSystem.GetInstance(game);
        return IsDefined(data) ? data.GetBedCredProgress() : 0;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetBedCredProgress(game: GameInstance) -> Int32 {
        return 0;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetBedCredThreshold(game: GameInstance) -> Int32 {
        let data = NA_DataSystem.GetInstance(game);
        return IsDefined(data) ? data.GetThresholdForLevel(data.GetBedCredLevel()) : 12;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetBedCredThreshold(game: GameInstance) -> Int32 {
        return 12;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetTotalShifts(game: GameInstance) -> Int32 {
        let data = NA_DataSystem.GetInstance(game);
        return IsDefined(data) ? data.GetTotalShifts() : 0;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetTotalShifts(game: GameInstance) -> Int32 {
        return 0;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetGoodShifts(game: GameInstance) -> Int32 {
        let data = NA_DataSystem.GetInstance(game);
        return IsDefined(data) ? data.GetGoodShifts() : 0;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetGoodShifts(game: GameInstance) -> Int32 {
        return 0;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetTotalNAEarnings(game: GameInstance) -> Int64 {
        let data = NA_DataSystem.GetInstance(game);
        return IsDefined(data) ? data.GetTotalEarnings() : 0l;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetTotalNAEarnings(game: GameInstance) -> Int64 {
        return 0l;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func AwardRankUpBedCred(game: GameInstance, rankTier: Int32) -> Int32 {
        let bonusBC = NABridge.GetRankUpBedCredReward(rankTier);
        if bonusBC <= 0 {
            return 0;
        }

        let data = NA_DataSystem.GetInstance(game);
        let qs = GameInstance.GetQuestsSystem(game);
        if !IsDefined(data) || !IsDefined(qs) {
            return 0;
        }

        // Updating na_bc_count triggers NA_DataSystem.OnBCCountChanged natively,
        // handling BedCred level-ups and notifications automatically.
        let newCount = data.GetBedCredProgress() + bonusBC;
        qs.SetFact(n"na_bc_count", newCount);
        NALog.Info(s"OnlyCyberGirls: Rank \(rankTier) fame awarded +\(bonusBC) BedCred points.");
        return bonusBC;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func AwardRankUpBedCred(game: GameInstance, rankTier: Int32) -> Int32 {
        return 0;
    }

    // ------------------------------------------------------------------------
    // Contact Me / VIP Meetup Condition & Booking Helpers
    // ------------------------------------------------------------------------

@if(ModuleExists("NegotiableAffection"))
    public static func CheckOutfitReady(game: GameInstance) -> Bool {
        let player = GetPlayer(game);
        let qs = GameInstance.GetQuestsSystem(game);
        if !IsDefined(player) || !IsDefined(qs) {
            return false;
        }
        player.CheckJoytoyOutfit();
        return qs.GetFact(n"na_outfit_bypass") == 1 || qs.GetFact(n"v_is_joytoy") == 1;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func CheckOutfitReady(game: GameInstance) -> Bool {
        return false;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func IsLockedOut(game: GameInstance) -> Bool {
        let qs = GameInstance.GetQuestsSystem(game);
        let data = NA_DataSystem.GetInstance(game);
        if IsDefined(qs) && qs.GetFact(n"na_lockout") == 1 {
            return true;
        }
        return IsDefined(data) && data.GetLockoutActive();
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func IsLockedOut(game: GameInstance) -> Bool {
        return false;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func IsMeetActive(game: GameInstance) -> Bool {
        let qs = GameInstance.GetQuestsSystem(game);
        if !IsDefined(qs) {
            return false;
        }
        return qs.GetFact(n"na_active") == 1 || qs.GetFact(n"na_v_is_working") == 1;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func IsMeetActive(game: GameInstance) -> Bool {
        return false;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetClientLoyaltyNote(game: GameInstance, subd: Int32, clientID: Int32) -> String {
        let clientData = NAClients.GetData(subd, clientID);
        let data = NA_DataSystem.GetInstance(game);
        if IsDefined(data) && data.IsClientDeceased(clientData.appearance) {
            return "[UNAVAILABLE]";
        }
        let sat = NA_API.GetClientSatisfaction(game, clientData.appearance, clientData.isMale);
        if NA_API.IsClientLoyal(game, clientData.appearance, clientData.isMale) {
            return s"[Loyal Patron - \(sat)% Sat]";
        }
        if sat > 0 {
            return s"[Returning Fan - \(sat)% Sat]";
        }
        return "[New Fan]";
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetClientLoyaltyNote(game: GameInstance, subd: Int32, clientID: Int32) -> String {
        return "[NA Not Installed]";
    }

@if(ModuleExists("NegotiableAffection"))
    public static func ResolveClientName(game: GameInstance, subd: Int32, clientID: Int32, fallbackName: String) -> String {
        let clientData = NAClients.GetData(subd, clientID);
        if StrLen(clientData.name) > 0 {
            return clientData.name;
        }
        return fallbackName;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func ResolveClientName(game: GameInstance, subd: Int32, clientID: Int32, fallbackName: String) -> String {
        return fallbackName;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func IsOfferEligibleForNA(game: GameInstance, subd: Int32, clientID: Int32) -> Bool {
        let clientData = NAClients.GetData(subd, clientID);
        let data = NA_DataSystem.GetInstance(game);
        if IsDefined(data) && data.IsClientDeceased(clientData.appearance) {
            return false;
        }
        let qs = GameInstance.GetQuestsSystem(game);
        let player = GetPlayer(game);
        if IsDefined(qs) && IsDefined(player) {
            let sexPref = qs.GetFact(n"na_sexuality");
            let isPlayerMale = Equals(player.GetResolvedGenderName(), n"Male");
            // 0 = Straight, 4 = Gay, 1/2/3 = Bi
            if sexPref == 0 && Equals(clientData.isMale, isPlayerMale) {
                return false;
            }
            if sexPref == 4 && NotEquals(clientData.isMale, isPlayerMale) {
                return false;
            }
        }
        return true;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func IsOfferEligibleForNA(game: GameInstance, subd: Int32, clientID: Int32) -> Bool {
        return true;
    }

@if(ModuleExists("NegotiableAffection"))
    // Maps each NA sub-district (Area 1-18) to its authentic NA_Client_List civilian/gang/NCPD subd sets.
    public static func GetAreaCivilianSubds(areaID: Int32) -> array<Int32> {
        switch areaID {
            case 1:  return [71, 72, 73, 74, 451, 452, 453, 454, 21, 22, 501]; // Northside: Tenants, Maelstrom, Hood, NCPD
            case 2:  return [21, 22, 31, 32, 33, 34, 471, 475, 476, 71, 72];   // Kabuki: Hood, Slackers, Tyger Claws, Tenants
            case 3:  return [71, 72, 73, 74, 21, 22, 31, 32, 475, 476, 501, 502]; // Little China (H10): Tenants, Hood, Slackers, Claws, NCPD
            case 4:  return [14, 15, 16, 17, 11, 12, 1, 2];                     // Arasaka Waterfront: Saka Corpo, Corpo, Rich
            case 5:  return [1, 2, 3, 31, 32, 33, 34, 475, 476, 477, 421];      // Japantown: Rich, Slackers, Tyger Claws, Punks
            case 6:  return [1, 2, 3, 11, 12, 13, 35];                          // Charter Hill: Rich, Corpo, Mall
            case 7:  return [1, 2, 3, 14, 15, 16, 17, 11, 12];                  // North Oak: Rich, Saka Corpo, Corpo
            case 8:  return [11, 12, 13, 1, 2, 3, 35, 501, 502];                // Downtown: Corpo, Rich, Mall, NCPD
            case 9:  return [11, 12, 13, 14, 15, 16, 17, 1, 2, 3];              // Corpo Plaza: Corpo, Saka Corpo, Rich
            case 10: return [51, 52, 53, 54, 461, 462, 463, 464, 21, 22, 501];  // The Glen: Stoop, Valentinos, Hood, NCPD
            case 11: return [1, 2, 3, 31, 32, 51, 52, 462, 463];                // Wellsprings: Rich, Slackers, Stoop, Valentinos
            case 12: return [51, 52, 53, 54, 461, 462, 463, 464, 71, 72];       // Vista Del Rey: Stoop, Valentinos, Tenants
            case 13: return [401, 71, 72, 73, 74, 21, 22, 431];                 // Arroyo: 6th Street, Tenants, Hood, Scavs
            case 14: return [401, 71, 72, 73, 74, 51, 52, 31, 32];              // Rancho Coronado: 6th Street, Tenants, Stoop, Slackers
            case 15: return [61, 62, 63, 64, 441, 431, 421];                    // Coastview (Pacifica): Creole, Voodoo Boys, Scavs, Punks
            case 16: return [61, 62, 63, 64, 441, 431];                         // West Wind Estate: Creole, Voodoo Boys, Scavs
            case 17: return [61, 62, 431, 1, 2, 11, 12];                        // Dogtown: Creole, Scavs, Rich, Corpo
            case 18: return [81, 82, 83, 84, 411, 401];                         // Badlands: Nomads, Aldecaldos, 6th Street
            default: return [71, 72, 21, 22, 1, 2, 11, 12];
        }
    }

@if(ModuleExists("NegotiableAffection"))
    // Maps each NA sub-district (Area 1-18) to district-authentic Named Lore NPCs from NA_Client_List (Rank 5-6 VIPs).
    public static func GetAreaNamedSubds(areaID: Int32) -> array<Int32> {
        switch areaID {
            case 1:  return [133, 280, 281, 148];                 // Northside: Dum Dum, Regina Jones, Rita Wheeler, Hasan
            case 2:  return [260, 269, 280, 132];                 // Kabuki: 8ug8ear, Sandra Dorsett, Regina Jones, Bryce
            case 3:  return [280, 149, 269, 135, 267];            // Little China: Regina Jones, Nix, Sandra Dorsett, Mike, Cheri
            case 4:  return [141, 150, 140, 270, 288];            // Arasaka Waterfront: Goro, Oda, Yorinobu, Hanako, Michiko
            case 5:  return [264, 279, 277, 145, 151, 281];       // Japantown: Blue Moon, Red Menace, Purpleforce, Fingers, Woodman, Rita
            case 6:  return [134, 272, 274, 278, 283];            // Charter Hill: Jefferson, Elizabeth Peralez, Lizzy Wizzy, Rachel, Ruth
            case 7:  return [274, 268, 270, 140, 288, 134];       // North Oak: Lizzy Wizzy, Denny, Hanako, Yorinobu, Michiko, Jefferson
            case 8:  return [146, 147, 263, 131, 274, 285];       // Downtown: Arthur Jenkins, Frank, Aurore, Aymeric, Lizzy Wizzy, Emilie
            case 9:  return [141, 150, 270, 146, 288, 290];       // Corpo Plaza: Goro, Oda, Hanako, Arthur Jenkins, Michiko, Nadezhda
            case 10: return [138, 139, 272, 134, 276];            // The Glen: Esquerdo, Certo, Elizabeth Peralez, Jefferson, Nika
            case 11: return [138, 284, 266, 131, 275];            // Wellsprings: Esquerdo, Cynthia, Bree, Aymeric, Meghan
            case 12: return [138, 139, 286, 271, 136];            // Vista Del Rey: Esquerdo, Certo, Joss, Lina Haley, Muamar
            case 13: return [136, 286, 262, 148, 287];            // Arroyo: Muamar, Joss, Angelica, Hasan, Rory
            case 14: return [136, 286, 271, 289];                 // Rancho Coronado: Muamar, Joss, Lina Haley, Nadia
            case 15: return [142, 261, 263, 131, 137];            // Coastview: Mr. Hands, Alex, Aurore, Aymeric, Paco
            case 16: return [142, 261, 137, 263];                 // West Wind Estate: Mr. Hands, Alex, Paco, Aurore
            case 17: return [142, 261, 263, 131, 137];            // Dogtown: Mr. Hands, Alex, Aurore, Aymeric, Paco
            case 18: return [143, 144, 291, 286];                 // Badlands: Saul, Mitch, Dakota, Joss
            default: return [264, 134, 272, 142, 274, 141];
        }
    }

@if(ModuleExists("NegotiableAffection"))
    // Deterministically picks an eligible (living + sexuality-compatible) NA_Client_List client
    // matching the current area/sub-district for a given meetup offer.
    public static func ResolveAreaClientForOffer(
        game: GameInstance,
        offer: MeetupOffer,
        areaIDOverride: Int32,
        out outSubd: Int32,
        out outClientID: Int32,
        out outNpcName: String
    ) -> Bool {
        let areaID = areaIDOverride;
        if areaID <= 0 {
            let sync = OnlyCyberGirlsNASyncSystem.GetInstance(game);
            if IsDefined(sync) {
                areaID = sync.GetCurrentBookingAreaID();
            }
        }
        if areaID <= 0 {
            areaID = 3;
        }

        // Rank 7-10 Celebrity VIP offers pull district-authentic Named Lore NPCs from NA_Client_List first
        if offer.minRankTier >= 7 {
            let namedPool = NABridge.GetAreaNamedSubds(areaID);
            let eligibleSubds: array<Int32>;
            let eligibleCids: array<Int32>;
            for s in namedPool {
                let cid = (s >= 100 && s <= 199) ? 5 : 1;
                if NABridge.IsOfferEligibleForNA(game, s, cid) {
                    ArrayPush(eligibleSubds, s);
                    ArrayPush(eligibleCids, cid);
                }
            }
            let nCount = ArraySize(eligibleSubds);
            if nCount > 0 {
                let idx = ((offer.id * 7) + (areaID * 3)) % nCount;
                if idx < 0 { idx = -idx; }
                outSubd = eligibleSubds[idx];
                outClientID = eligibleCids[idx];
                outNpcName = NABridge.ResolveClientName(game, outSubd, outClientID, offer.npcName);
                return true;
            }
        }

        // Standard offers (and fallback when no named NPC matches sexuality) pull from the area's NA_Client_List sets
        let civSets = NABridge.GetAreaCivilianSubds(areaID);
        let setCount = ArraySize(civSets);
        if setCount > 0 {
            let eligibleSubds: array<Int32>;
            let eligibleCids: array<Int32>;
            let si: Int32 = 0;
            while si < setCount {
                let s = civSets[si];
                let cid: Int32 = 1;
                while cid <= 8 {
                    if NABridge.IsOfferEligibleForNA(game, s, cid) {
                        ArrayPush(eligibleSubds, s);
                        ArrayPush(eligibleCids, cid);
                    }
                    cid += 1;
                }
                si += 1;
            }
            let cCount = ArraySize(eligibleSubds);
            if cCount > 0 {
                let idx = ((offer.id * 11) + (areaID * 5)) % cCount;
                if idx < 0 { idx = -idx; }
                outSubd = eligibleSubds[idx];
                outClientID = eligibleCids[idx];
                outNpcName = NABridge.ResolveClientName(game, outSubd, outClientID, offer.npcName);
                return true;
            }
        }

        outSubd = offer.subd;
        outClientID = offer.clientID;
        outNpcName = NABridge.ResolveClientName(game, offer.subd, offer.clientID, offer.npcName);
        return false;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func ResolveAreaClientForOffer(
        game: GameInstance,
        offer: MeetupOffer,
        areaIDOverride: Int32,
        out outSubd: Int32,
        out outClientID: Int32,
        out outNpcName: String
    ) -> Bool {
        outSubd = offer.subd;
        outClientID = offer.clientID;
        outNpcName = offer.npcName;
        return false;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func SetBrowserOpen(game: GameInstance, isOpen: Bool) -> Void {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(game);
        if IsDefined(sync) {
            sync.SetBrowserOpen(isOpen);
        }
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func SetBrowserOpen(game: GameInstance, isOpen: Bool) -> Void {
    }

@if(ModuleExists("NegotiableAffection"))
    public static func CanBookFromCurrentPC(game: GameInstance, out venueOrReason: String) -> Bool {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(game);
        if IsDefined(sync) {
            return sync.CanBookFromCurrentPC(venueOrReason);
        }
        venueOrReason = "Negotiable Affection sync system unavailable.";
        return false;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func CanBookFromCurrentPC(game: GameInstance, out venueOrReason: String) -> Bool {
        venueOrReason = "Negotiable Affection is not installed.";
        return false;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func BookMeetup(game: GameInstance, offer: MeetupOffer, out failReason: String) -> Bool {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(game);
        if IsDefined(sync) {
            return sync.BookMeetup(offer, failReason);
        }
        failReason = "Negotiable Affection sync system unavailable.";
        return false;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func BookMeetup(game: GameInstance, offer: MeetupOffer, out failReason: String) -> Bool {
        failReason = "Negotiable Affection is not installed.";
        return false;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func CancelMeetup(game: GameInstance) -> Void {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(game);
        if IsDefined(sync) {
            sync.CancelMeetup();
        }
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func CancelMeetup(game: GameInstance) -> Void {
    }

@if(ModuleExists("NegotiableAffection"))
    public static func HasBookedMeetup(game: GameInstance) -> Bool {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(game);
        return IsDefined(sync) && sync.HasBookedMeetup();
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func HasBookedMeetup(game: GameInstance) -> Bool {
        return false;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetBookedMeetupSummary(game: GameInstance) -> String {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(game);
        return IsDefined(sync) ? sync.GetBookedMeetupSummary() : "";
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetBookedMeetupSummary(game: GameInstance) -> String {
        return "";
    }

@if(ModuleExists("NegotiableAffection"))
    public static func RepinMeetupGPS(game: GameInstance) -> Bool {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(game);
        return IsDefined(sync) && sync.RepinMeetupGPS();
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func RepinMeetupGPS(game: GameInstance) -> Bool {
        return false;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetTopLoyalClientLines(game: GameInstance, maxCount: Int32) -> array<String> {
        let lines: array<String>;
        let data = NA_DataSystem.GetInstance(game);
        if !IsDefined(data) {
            return lines;
        }

        let memories = data.GetAllMemories();
        let n = ArraySize(memories);
        if n == 0 {
            return lines;
        }

        // Insertion sort descending by satisfaction, then totalEarnings
        let i: Int32 = 1;
        while i < n {
            let key = memories[i];
            let j: Int32 = i - 1;
            while j >= 0 && (memories[j].satisfaction < key.satisfaction || (memories[j].satisfaction == key.satisfaction && memories[j].totalEarnings < key.totalEarnings)) {
                memories[j + 1] = memories[j];
                j -= 1;
            }
            memories[j + 1] = key;
            i += 1;
        }

        let limit = Min(n, maxCount);
        let k: Int32 = 0;
        while k < limit {
            let m = memories[k];
            let tier = NA_API.GetClientSatisfactionTier(game, m.appearance, m.isMale);
            let loyalTag = (m.satisfaction >= 80 && m.totalEncounters >= 3) ? " [LOYAL]" : "";
            let label = NAClients.GetName(m.appearance, m.isMale);
            if StrLen(label) == 0 {
                label = NameToString(m.appearance);
            }
            ArrayPush(lines, s"\(label) — \(m.satisfaction)% \(tier)\(loyalTag)  |  \(m.totalEncounters) meets  |  €$\(m.totalEarnings)");
            k += 1;
        }
        return lines;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetTopLoyalClientLines(game: GameInstance, maxCount: Int32) -> array<String> {
        let lines: array<String>;
        return lines;
    }

@if(ModuleExists("NegotiableAffection"))
    // Silently mirrors NA's cash payout bonuses (BedCred +1%/lv, Random Tip +10-30%, Joyware +5%/tier)
    // without exposing any source breakdown in the UI.
    public static func GetSilentNACashMultiplierBonusPct(game: GameInstance) -> Int32 {
        let qs = GameInstance.GetQuestsSystem(game);
        let data = NA_DataSystem.GetInstance(game);
        let bonus: Int32 = RandRange(10, 31); // NA random tip (+10% to +30%)
        if IsDefined(data) {
            bonus += Clamp(data.GetBedCredLevel(), 0, 100); // NA BedCred (+1% per level)
        }
        if IsDefined(qs) {
            let jw = Clamp(qs.GetFact(n"na_smoothskin_tier"), 0, 11)
                   + Clamp(qs.GetFact(n"na_velvettouch_tier"), 0, 11)
                   + Clamp(qs.GetFact(n"na_neverlock_tier"), 0, 11)
                   + Clamp(qs.GetFact(n"na_rawdog_tier"), 0, 11);
            bonus += (jw * 5); // NA Joyware (+5% per tier)
        }
        return bonus;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetSilentNACashMultiplierBonusPct(game: GameInstance) -> Int32 {
        return RandRange(10, 31);
    }

@if(ModuleExists("NegotiableAffection"))
    // Respects NA's global basePriceMultiplier setting (na_base_price_multi, 100 = 1.0x).
    public static func GetSilentNAGlobalPayScalePct(game: GameInstance) -> Int32 {
        let qs = GameInstance.GetQuestsSystem(game);
        if IsDefined(qs) {
            let multi = qs.GetFact(n"na_base_price_multi");
            if multi > 0 {
                return Clamp(multi, 10, 500);
            }
        }
        return 100;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetSilentNAGlobalPayScalePct(game: GameInstance) -> Int32 {
        return 100;
    }

    private static func IsTier3PlusQuality(q: gamedataQuality) -> Bool {
        return Equals(q, gamedataQuality.Rare)
            || Equals(q, gamedataQuality.RarePlus)
            || Equals(q, gamedataQuality.Epic)
            || Equals(q, gamedataQuality.EpicPlus)
            || Equals(q, gamedataQuality.Legendary)
            || Equals(q, gamedataQuality.LegendaryPlus)
            || Equals(q, gamedataQuality.LegendaryPlusPlus);
    }

    private static func IsDollChipRecordName(raw: String) -> Bool {
        if StrLen(raw) == 0 {
            return false;
        }
        return StrContains(raw, "DollChip")
            || StrContains(raw, "dollchip")
            || StrContains(raw, "Doll_Chip")
            || StrContains(raw, "doll_chip")
            || (StrContains(raw, "Doll") && StrContains(raw, "Chip"))
            || (StrContains(raw, "doll") && StrContains(raw, "chip"));
    }

    // Checks if V currently has a Tier 3+ (Rare or higher) DollChip cyberware installed.
    public static func HasDollChipTier3Plus(game: GameInstance) -> Bool {
        let qs = GameInstance.GetQuestsSystem(game);
        if IsDefined(qs) {
            if qs.GetFact(n"dollchip_tier") >= 3 || qs.GetFact(n"na_dollchip_tier") >= 3 {
                return true;
            }
        }
        let player = GetPlayer(game);
        if !IsDefined(player) {
            return false;
        }
        let eqData = EquipmentSystem.GetData(player);
        let ts = GameInstance.GetTransactionSystem(game);
        if !IsDefined(eqData) || !IsDefined(ts) {
            return false;
        }

        let areas: array<gamedataEquipmentArea>;
        ArrayPush(areas, gamedataEquipmentArea.FrontalCortexCW);
        ArrayPush(areas, gamedataEquipmentArea.SystemReplacementCW);
        ArrayPush(areas, gamedataEquipmentArea.NervousSystemCW);
        ArrayPush(areas, gamedataEquipmentArea.IntegumentarySystemCW);
        ArrayPush(areas, gamedataEquipmentArea.CardiovascularSystemCW);
        ArrayPush(areas, gamedataEquipmentArea.MusculoskeletalSystemCW);
        ArrayPush(areas, gamedataEquipmentArea.EyesCW);
        ArrayPush(areas, gamedataEquipmentArea.HandsCW);
        ArrayPush(areas, gamedataEquipmentArea.ArmsCW);
        ArrayPush(areas, gamedataEquipmentArea.LegsCW);

        for area in areas {
            let slots = eqData.GetNumberOfSlots(area);
            let s: Int32 = 0;
            while s < slots {
                let itemID = eqData.GetItemInEquipSlot(area, s);
                if ItemID.IsValid(itemID) {
                    let tdb = ItemID.GetTDBID(itemID);
                    let idStr = TDBID.ToStringDEBUG(tdb);
                    let rec = TweakDBInterface.GetItemRecord(tdb);
                    let friendly = IsDefined(rec) ? rec.FriendlyName() : "";
                    if NABridge.IsDollChipRecordName(idStr) || NABridge.IsDollChipRecordName(friendly) {
                        let itemData = ts.GetItemData(player, itemID);
                        if IsDefined(itemData) && NABridge.IsTier3PlusQuality(RPGManager.GetItemDataQuality(itemData)) {
                            return true;
                        }
                    }
                }
                s += 1;
            }
        }
        return false;
    }

@if(ModuleExists("NegotiableAffection"))
    public static func GetHygienePct(game: GameInstance) -> Int32 {
        let hygieneSys = NA_HygieneSystem.GetInstance(game);
        if IsDefined(hygieneSys) {
            return Clamp(Cast<Int32>(hygieneSys.GetHygieneValue(game)), 0, 100);
        }
        return 100;
    }

@if(!ModuleExists("NegotiableAffection"))
    public static func GetHygienePct(game: GameInstance) -> Int32 {
        return 100;
    }
}

// ============================================================================
// NEGOTIABLE AFFECTION LIVE SYNERGY SYSTEM
// Uses NA's public API + QuestsSystem fact listeners (no fragile hooks).
// ============================================================================

@if(ModuleExists("NegotiableAffection"))
public class OCSMeetupMappinData extends MappinScriptData {
    public let npcName: String;
    public let spotName: String;
    public let district: String;
    public let venueName: String;
    public let bonusEddies: Int32;

    public static func Create(npcName: String, spotName: String, district: String, venueName: String, bonusEddies: Int32) -> ref<OCSMeetupMappinData> {
        let d = new OCSMeetupMappinData();
        d.npcName = npcName;
        d.spotName = spotName;
        d.district = district;
        d.venueName = venueName;
        d.bonusEddies = bonusEddies;
        return d;
    }
}

@if(ModuleExists("NegotiableAffection"))
public class OCSNABeatBoostCallback extends DelayCallback {
    private let m_game: GameInstance;

    public static func Create(game: GameInstance) -> ref<OCSNABeatBoostCallback> {
        let cb = new OCSNABeatBoostCallback();
        cb.m_game = game;
        return cb;
    }

    public func Call() -> Void {
        let sys = OnlyCyberGirlsNASyncSystem.GetInstance(this.m_game);
        if IsDefined(sys) {
            sys.OnBeatBoostTick();
        }
    }
}

@if(ModuleExists("NegotiableAffection"))
public class OCSNAMeetupMonitorCallback extends DelayCallback {
    private let m_game: GameInstance;
    private let m_seq: Int32;

    public static func Create(game: GameInstance, seq: Int32) -> ref<OCSNAMeetupMonitorCallback> {
        let cb = new OCSNAMeetupMonitorCallback();
        cb.m_game = game;
        cb.m_seq = seq;
        return cb;
    }

    public func Call() -> Void {
        let sys = OnlyCyberGirlsNASyncSystem.GetInstance(this.m_game);
        if IsDefined(sys) {
            sys.OnMeetupMonitorTick(this.m_seq);
        }
    }
}

@if(ModuleExists("NegotiableAffection"))
public class OnlyCyberGirlsNASyncSystem extends ScriptableSystem {
    private let m_payoutListenerId: Uint32;
    private let m_msgListenerId: Uint32;
    private let m_subdListenerId: Uint32;
    private let m_activeClientListenerId: Uint32;
    private let m_failedListenerId: Uint32;
    private let m_robbedListenerId: Uint32;
    private let m_areaListenerId: Uint32;
    private let m_localListenerId: Uint32;
    private let m_eventResultListenerId: Uint32;
    private let m_beatBoostActive: Bool;
    private let m_isBrowserOpen: Bool;

    // Booked VIP meetup state (persistent across save/load; strings restored from IDs/coords on load)
    private persistent let m_hasBookedMeetup: Bool;
    private persistent let m_bookedOfferId: Int32;
    private persistent let m_bookedSubd: Int32;
    private persistent let m_bookedClientID: Int32;
    private persistent let m_bookedVipBonus: Int32;
    private persistent let m_bookedBonusSubs: Int32;
    private persistent let m_bookedAreaID: Int32;
    private persistent let m_bookedLocalID: Int32;
    private persistent let m_bookedPoncLoc: Int32;
    private persistent let m_bookedPosX: Float;
    private persistent let m_bookedPosY: Float;
    private persistent let m_bookedPosZ: Float;

    private let m_meetupTriggered: Bool;
    private let m_bookedNpcName: String;
    private let m_bookedTier: String;
    private let m_bookedSpotName: String;
    private let m_bookedDistrict: String;
    private let m_bookedVenueName: String;
    private let m_bookedPos: Vector4;
    private let m_hasMappin: Bool;
    private let m_mappinId: NewMappinID;
    private let m_hasGpsMappin: Bool;
    private let m_gpsMappinId: NewMappinID;
    private let m_hasWorldMarker: Bool;
    private let m_worldMarkerId: NewMappinID;
    private let m_pinSnappedOnArrival: Bool;
    private let m_gpsRefreshedOutdoors: Bool;
    private let m_bookOriginPos: Vector4;
    private let m_hasLastMonitorPos: Bool;
    private let m_lastMonitorPos: Vector4;

    // Temporary NA risk-setting overrides active ONLY while a booked VIP meetup is running
    private let m_naSettingsOverridden: Bool;
    private let m_savedFailToFind: Bool;
    private let m_savedEnableTheft: Bool;
    private let m_savedBaseRisk: Int32;
    private let m_savedTheftRisk: Int32;
    private let m_savedRunnerRisk: Int32;
    private let m_inputRegistered: Bool;
    private let m_lastOutfitWarnTime: Float;
    private let m_meetupTriggerTime: Float;
    private let m_meetupMonitorSeq: Int32;
    private let m_hudTrackerPanel: wref<inkCompoundWidget>;
    private let m_hudTrackerTitle: wref<inkText>;
    private let m_hudTrackerObjective: wref<inkText>;
    private let m_hudTrackerMeta: wref<inkText>;

    public static func GetInstance(game: GameInstance) -> ref<OnlyCyberGirlsNASyncSystem> {
        return GameInstance.GetScriptableSystemsContainer(game).Get(n"OnlyCyberGirls.Integrations.OnlyCyberGirlsNASyncSystem") as OnlyCyberGirlsNASyncSystem;
    }

    private func OnAttach() -> Void {
        GameInstance.GetCallbackSystem()
            .RegisterCallback(n"Session/Ready", this, n"OnSessionReady")
            .SetLifetime(CallbackLifetime.Forever);
    }

    private func UnregisterQuestListeners(qs: ref<QuestsSystem>) -> Void {
        if !IsDefined(qs) {
            return;
        }
        if this.m_payoutListenerId != 0u {
            qs.UnregisterListener(n"na_trigger_payout", this.m_payoutListenerId);
            this.m_payoutListenerId = 0u;
        }
        if this.m_msgListenerId != 0u {
            qs.UnregisterListener(n"na_trigger_message", this.m_msgListenerId);
            this.m_msgListenerId = 0u;
        }
        if this.m_subdListenerId != 0u {
            qs.UnregisterListener(n"na_subd", this.m_subdListenerId);
            this.m_subdListenerId = 0u;
        }
        if this.m_activeClientListenerId != 0u {
            qs.UnregisterListener(n"na_active_client", this.m_activeClientListenerId);
            this.m_activeClientListenerId = 0u;
        }
        if this.m_failedListenerId != 0u {
            qs.UnregisterListener(n"na_failed", this.m_failedListenerId);
            this.m_failedListenerId = 0u;
        }
        if this.m_robbedListenerId != 0u {
            qs.UnregisterListener(n"na_robbed", this.m_robbedListenerId);
            this.m_robbedListenerId = 0u;
        }
        if this.m_areaListenerId != 0u {
            qs.UnregisterListener(n"na_current_area", this.m_areaListenerId);
            this.m_areaListenerId = 0u;
        }
        if this.m_localListenerId != 0u {
            qs.UnregisterListener(n"na_local", this.m_localListenerId);
            this.m_localListenerId = 0u;
        }
        if this.m_eventResultListenerId != 0u {
            qs.UnregisterListener(n"na_event_result", this.m_eventResultListenerId);
            this.m_eventResultListenerId = 0u;
        }
    }

    private cb func OnSessionReady(event: ref<GameSessionEvent>) -> Void {
        let game = this.GetGameInstance();
        let qs = GameInstance.GetQuestsSystem(game);
        if !IsDefined(qs) {
            return;
        }

        // Prevent duplicate listener registrations across reloads
        this.UnregisterQuestListeners(qs);

        this.m_payoutListenerId = qs.RegisterListener(n"na_trigger_payout", this, n"OnNAPayoutTriggered");
        this.m_msgListenerId = qs.RegisterListener(n"na_trigger_message", this, n"OnNAMessageTriggered");
        this.m_subdListenerId = qs.RegisterListener(n"na_subd", this, n"OnNASubdChanged");
        this.m_activeClientListenerId = qs.RegisterListener(n"na_active_client", this, n"OnNAActiveClientChanged");
        this.m_failedListenerId = qs.RegisterListener(n"na_failed", this, n"OnNAFailedChanged");
        this.m_robbedListenerId = qs.RegisterListener(n"na_robbed", this, n"OnNARobbedChanged");
        this.m_areaListenerId = qs.RegisterListener(n"na_current_area", this, n"OnNACurrentAreaChanged");
        this.m_localListenerId = qs.RegisterListener(n"na_local", this, n"OnNALocalChanged");
        this.m_eventResultListenerId = qs.RegisterListener(n"na_event_result", this, n"OnNAEventResultChanged");
        this.m_beatBoostActive = false;
        this.m_isBrowserOpen = false;
        this.m_meetupTriggered = false;
        this.m_hasMappin = false;
        this.m_hasGpsMappin = false;
        this.m_hasWorldMarker = false;
        this.m_pinSnappedOnArrival = false;
        this.m_gpsRefreshedOutdoors = true;
        this.m_hasLastMonitorPos = false;
        this.m_inputRegistered = false;
        this.m_lastOutfitWarnTime = -999.0;

        // Restore any booked meetup that was saved before exiting/reloading
        if this.m_hasBookedMeetup {
            this.RestoreSavedMeetup(game);
        }

        NALog.Info("OnlyCyberGirls: Negotiable Affection synergy listener ready.");
    }

    private func PredictVenueName(game: GameInstance, areaID: Int32) -> String {
        let resolver = NA_SceneResolver.GetInstance(game);
        if !IsDefined(resolver) || areaID <= 0 {
            return "";
        }
        let qs = GameInstance.GetQuestsSystem(game);
        let targetLocal: Int32 = this.m_bookedLocalID;
        if targetLocal <= 0 {
            targetLocal = 1;
            if areaID == 3 {
                targetLocal = (IsDefined(qs) && qs.GetFact(n"na_impch") == 1) ? 1 : 2;
            } else if areaID == 18 {
                targetLocal = 2;
            }
        }
        return resolver.GetSceneLocationName(areaID, targetLocal);
    }

    // Checks if a candidate NA street-supported apartment/motel is within 100m of the booking PC.
    // Tracks both enabled venues and disabled (RCF toggle OFF) venues so we can give an exact reason if blocked.
    private func TryMatchNAVenue(
        qs: ref<QuestsSystem>,
        pcPos: Vector4,
        candX: Float,
        candY: Float,
        candZ: Float,
        mapFact: CName,
        candArea: Int32,
        candLocal: Int32,
        candName: String,
        out bestDist: Float,
        out outArea: Int32,
        out outLocal: Int32,
        out outName: String,
        out bestDisabledDist: Float,
        out outDisabledName: String
    ) -> Void {
        let d = Vector4.Distance(pcPos, new Vector4(candX, candY, candZ, 1.0));
        if d > 100.0 {
            return;
        }
        let isEnabled = Equals(mapFact, n"na_location_default") || (IsDefined(qs) && qs.GetFact(mapFact) == 1);
        if isEnabled {
            if d < bestDist {
                bestDist = d;
                outArea = candArea;
                outLocal = candLocal;
                outName = candName;
            }
        } else if d < bestDisabledDist {
            bestDisabledDist = d;
            outDisabledName = candName;
        }
    }

    private func TryMatchClubVenue(
        pcPos: Vector4,
        candX: Float,
        candY: Float,
        candZ: Float,
        clubName: String,
        out bestClubDist: Float,
        out outClubName: String
    ) -> Void {
        let d = Vector4.Distance(pcPos, new Vector4(candX, candY, candZ, 1.0));
        if d <= 100.0 && d < bestClubDist {
            bestClubDist = d;
            outClubName = clubName;
        }
    }

    // Validates whether the current PC sits inside an active NA_SceneResolver-supported apartment or motel.
    // Blocks unsupported modded apartments, disabled RCF Custom Locations, and Club/House venues.
    private func EvaluateBookingApartment(
        game: GameInstance,
        pcPos: Vector4,
        out outArea: Int32,
        out outLocal: Int32,
        out outName: String,
        out outBlockReason: String
    ) -> Bool {
        let qs = GameInstance.GetQuestsSystem(game);
        let bestDist: Float = 999999.0;
        let bestDisabledDist: Float = 999999.0;
        let disabledName: String = "";
        outArea = 0;
        outLocal = 0;
        outName = "";
        outBlockReason = "";

        // Watson (Northside, Kabuki, Little China, Arasaka Waterfront)
        this.TryMatchNAVenue(qs, pcPos, -1496.89, 2229.76, 22.21, n"na_location_default", 1, 1, "Northside Apartment", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -2209.51, 1735.56, 20.00, n"na_rah", 4, 3, "Konpeki Plaza", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -1250.96, 1982.04, 12.02, n"na_location_default", 2, 1, "Kabuki Motel", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -1128.83, 1312.59, 27.98, n"na_rent", 2, 2, "No-Tell Motel", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -1162.73, 1577.85, 23.12, n"na_yaibapen", 2, 3, "Yaiba Penthouse", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -1569.06, 1108.72, 17.18, n"na_impch", 3, 1, "Impoverished Little China", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -1390.40, 1273.75, 123.08, n"na_location_default", 3, 2, "H10 Apartment", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);

        // Westbrook (Japantown, Charter Hill, North Oak)
        this.TryMatchNAVenue(qs, pcPos, -785.15, 978.02, 28.21, n"na_location_default", 5, 1, "Japantown Apartment", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -659.34, 853.87, 32.30, n"na_location_default", 5, 2, "Jig-Jig Street", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -638.00, 874.65, 19.94, n"na_moxxx", 5, 3, "Moxxx Apartment", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -374.59, 1223.45, 23.42, n"na_impjpn", 5, 4, "Impoverished Japantown", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -330.06, -47.27, 7.22, n"na_longshore", 6, 1, "Longshore Apartment", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, 519.73, 1110.87, 215.92, n"na_northoak", 7, 1, "402 North Oak", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);

        // City Center & Heywood
        this.TryMatchNAVenue(qs, pcPos, -1612.70, 364.71, 49.21, n"na_location_default", 9, 1, "Corpo Plaza Apartment", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -1529.91, -973.19, 91.20, n"na_location_default", 10, 1, "The Glen Apartment", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -1578.14, -1062.29, 9.25, n"na_impgln", 10, 2, "Impoverished Glen", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -2261.61, -1142.81, 44.79, n"na_lp_sf", 11, 1, "Las Palapas Tower", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -882.82, 137.85, 13.10, n"na_petrel", 12, 1, "Petrel Street Apartment", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);

        // Santo Domingo, Pacifica & Badlands
        this.TryMatchNAVenue(qs, pcPos, -564.86, -812.73, 8.20, n"na_location_default", 13, 1, "Dewdrop Inn", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -1053.26, -1508.80, 30.74, n"na_rent", 13, 2, "Las Palapas Motel", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -694.61, -920.01, 7.38, n"na_arroyo", 13, 3, "Arroyo Safehouse", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -49.01, -1769.31, -5.34, n"na_impsd", 14, 1, "Impoverished Rancho Coronado", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, -1929.27, -1678.33, 18.05, n"na_pacificapier", 15, 1, "Pacifica Pier Hideout", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, 1659.38, -795.19, 49.91, n"na_location_default", 18, 2, "Sunset Motel", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, 3429.05, -368.21, 133.56, n"na_location_default", 18, 1, "Camp Tent", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);
        this.TryMatchNAVenue(qs, pcPos, 1801.40, 2287.83, 180.38, n"na_location_default", 18, 1, "Camp Tent", bestDist, outArea, outLocal, outName, bestDisabledDist, disabledName);

        if outArea > 0 {
            return true;
        }

        if StrLen(disabledName) > 0 {
            outBlockReason = s"\(disabledName) is disabled in Negotiable Affection. Enable it under F8 -> Negotiable Affection -> Custom Locations to book here.";
            return false;
        }

        let bestClubDist: Float = 999999.0;
        let clubName: String = "";
        this.TryMatchClubVenue(pcPos, -1653.89, 1017.06, 159.83, "Riot Penthouse", bestClubDist, clubName);
        this.TryMatchClubVenue(pcPos, -1455.75, 1042.50, 28.69, "Afterlife", bestClubDist, clubName);
        this.TryMatchClubVenue(pcPos, -325.59, 252.02, 212.07, "Dark Matter", bestClubDist, clubName);
        this.TryMatchClubVenue(pcPos, -2342.47, -373.68, 13.02, "BeHot", bestClubDist, clubName);
        this.TryMatchClubVenue(pcPos, -1177.40, 1581.68, 27.66, "Lizzie's Bar", bestClubDist, clubName);

        if StrLen(clubName) > 0 {
            outBlockReason = s"\(clubName) is a Club/House venue in NA (not a street apartment). Book from an NA-supported apartment instead.";
            return false;
        }

        outBlockReason = "Unsupported apartment/PC for Negotiable Affection. Book from an NA-supported apartment (H10, Northside, Japantown, Corpo Plaza, The Glen, or an enabled NA Custom Location).";
        return false;
    }

    public func GetCurrentBookingAreaID() -> Int32 {
        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        if !IsDefined(player) {
            return 3;
        }
        let pos = player.GetWorldPosition();
        let areaID: Int32 = 0;
        let localID: Int32 = 0;
        let venueName: String = "";
        let reason: String = "";
        if this.EvaluateBookingApartment(game, pos, areaID, localID, venueName, reason) && areaID > 0 {
            return areaID;
        }
        let distSys = NA_DistrictSystem.GetInstance(game);
        if IsDefined(distSys) {
            areaID = distSys.GetAreaID(game);
            if areaID > 0 {
                return areaID;
            }
        }
        let nearSpot = MeetupSpotPool.FindSpotNear(pos);
        return nearSpot.areaID > 0 ? nearSpot.areaID : 3;
    }

    public func CanBookFromCurrentPC(out venueOrReason: String) -> Bool {
        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        if !IsDefined(player) {
            venueOrReason = "Player not available.";
            return false;
        }
        let areaID: Int32 = 0;
        let localID: Int32 = 0;
        let venueName: String = "";
        let reason: String = "";
        if this.EvaluateBookingApartment(game, player.GetWorldPosition(), areaID, localID, venueName, reason) {
            venueOrReason = venueName;
            return true;
        }
        venueOrReason = reason;
        return false;
    }

    private func RegisterMeetupPins(game: GameInstance) -> Void {
        this.ClearMeetupMappin();
        let mappinSys = GameInstance.GetMappinSystem(game);
        if !IsDefined(mappinSys) {
            return;
        }

        let mappinData: MappinData;
        // 1. Unremovable Neon Pink pin on World Map & Minimap (ServicePointDropPointVariant is clickable for GPS on World Map)
        mappinData.mappinType = t"Mappins.DropPointStaticMappin";
        mappinData.variant = gamedataMappinVariant.ServicePointDropPointVariant;
        mappinData.active = true;
        mappinData.visibleThroughWalls = true;
        mappinData.scriptData = OCSMeetupMappinData.Create(
            this.m_bookedNpcName,
            this.m_bookedSpotName,
            this.m_bookedDistrict,
            this.m_bookedVenueName,
            this.m_bookedVipBonus
        );
        this.m_mappinId = mappinSys.RegisterMappin(mappinData, this.m_bookedPos);
        mappinSys.SetMappinActive(this.m_mappinId, true);
        this.m_hasMappin = true;

        // 2. Single 3D marker handoff:
        //    > 30m away -> CustomPositionVariant GPS pin (draws minimap route + 1 3D marker)
        //   <= 30m away -> DefaultQuestVariant 3D marker (+1.35m, never auto-dismisses on arrival)
        let player = GetPlayer(game);
        let closeRange = false;
        if IsDefined(player) {
            let pp = player.GetWorldPosition();
            let dx = pp.X - this.m_bookedPos.X;
            let dy = pp.Y - this.m_bookedPos.Y;
            closeRange = SqrtF((dx * dx) + (dy * dy)) <= 30.0 && AbsF(pp.Z - this.m_bookedPos.Z) <= 12.0;
        }

        if closeRange {
            let worldData: MappinData;
            worldData.mappinType = t"Mappins.DefaultStaticMappin";
            worldData.variant = gamedataMappinVariant.DefaultQuestVariant;
            worldData.active = true;
            worldData.visibleThroughWalls = true;
            worldData.scriptData = OCSMeetupMappinData.Create(
                this.m_bookedNpcName,
                this.m_bookedSpotName,
                this.m_bookedDistrict,
                this.m_bookedVenueName,
                this.m_bookedVipBonus
            );
            let markerPos = new Vector4(this.m_bookedPos.X, this.m_bookedPos.Y, this.m_bookedPos.Z + 1.35, 1.0);
            this.m_worldMarkerId = mappinSys.RegisterMappin(worldData, markerPos);
            mappinSys.SetMappinActive(this.m_worldMarkerId, true);
            this.m_hasWorldMarker = true;
        } else {
            let gpsData: MappinData;
            gpsData.mappinType = t"Mappins.DefaultStaticMappin";
            gpsData.variant = gamedataMappinVariant.CustomPositionVariant;
            gpsData.active = true;
            gpsData.visibleThroughWalls = true;
            gpsData.scriptData = OCSMeetupMappinData.Create(
                this.m_bookedNpcName,
                this.m_bookedSpotName,
                this.m_bookedDistrict,
                this.m_bookedVenueName,
                this.m_bookedVipBonus
            );
            this.m_gpsMappinId = mappinSys.RegisterMappin(gpsData, this.m_bookedPos);
            mappinSys.SetMappinActive(this.m_gpsMappinId, true);
            this.m_hasGpsMappin = true;
        }
    }

    private func RestoreSavedMeetup(game: GameInstance) -> Void {
        let savedZ = this.m_bookedPosZ;
        if savedZ < -50.0 || savedZ > 500.0 {
            savedZ = 15.0;
        }
        this.m_bookedPos = new Vector4(this.m_bookedPosX, this.m_bookedPosY, savedZ, 1.0);
        let spot = MeetupSpotPool.FindSpotNear(this.m_bookedPos);
        if this.m_bookedAreaID <= 0 {
            this.m_bookedAreaID = spot.areaID;
        }
        if this.m_bookedPosZ < -50.0 || this.m_bookedPosZ > 500.0 {
            this.m_bookedPos.Z = spot.pos.Z;
            this.m_bookedPosZ = spot.pos.Z;
        }
        StreetBridge.ResolveSpotLabel(game, this.m_bookedPos, spot.name, spot.district, this.m_bookedSpotName, this.m_bookedDistrict);
        this.m_bookedVenueName = this.PredictVenueName(game, this.m_bookedAreaID);

        let offer: MeetupOffer;
        if ContactPool.GetOfferById(this.m_bookedOfferId, offer) {
            this.m_bookedNpcName = NABridge.ResolveClientName(game, this.m_bookedSubd, this.m_bookedClientID, offer.npcName);
            this.m_bookedTier = offer.clientTier;
        } else {
            this.m_bookedNpcName = NABridge.ResolveClientName(game, this.m_bookedSubd, this.m_bookedClientID, "VIP Fan");
            this.m_bookedTier = "VIP Fan";
        }

        this.RegisterMeetupPins(game);
        this.UpdateTrackerHUD();
        this.m_meetupMonitorSeq += 1;
        NALog.Info(s"OnlyCyberGirls: Restored saved meetup with \(this.m_bookedNpcName) at \(this.m_bookedSpotName) (\(this.m_bookedDistrict)).");
        GameInstance.GetDelaySystem(game).DelayCallback(
            OCSNAMeetupMonitorCallback.Create(game, this.m_meetupMonitorSeq),
            1.5,
            false
        );
    }

    public func SetBrowserOpen(isOpen: Bool) -> Void {
        this.m_isBrowserOpen = isOpen;
    }

    public func HasBookedMeetup() -> Bool {
        return this.m_hasBookedMeetup;
    }

    public func IsBookedMeetupActive() -> Bool {
        return this.m_hasBookedMeetup && this.m_meetupTriggered;
    }

    public func GetJournalMeetupDetails(
        out outTitle: String,
        out outObjective: String,
        out outMeta: String
    ) -> Bool {
        if !this.m_hasBookedMeetup {
            return false;
        }
        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        let distPart = "";
        if IsDefined(player) && !this.m_meetupTriggered {
            let d = Cast<Int32>(Vector4.Distance(player.GetWorldPosition(), this.m_bookedPos));
            distPart = s"  |  \(d)m away";
        } else if this.m_meetupTriggered {
            distPart = "  |  IN PROGRESS";
        }
        let venuePart = StrLen(this.m_bookedVenueName) > 0 ? s"Venue: \(this.m_bookedVenueName)  |  " : "";
        outTitle = s"ONLY CYBERGIRLS: MEET \(this.m_bookedNpcName) [\(this.m_bookedTier)]";
        if this.m_meetupTriggered {
            outObjective = s"Complete your VIP meetup with \(this.m_bookedNpcName).";
        } else {
            outObjective = s"Go to \(this.m_bookedSpotName) (\(this.m_bookedDistrict)) in your Joytoy outfit & press [F].";
        }
        outMeta = s"\(venuePart)+€$\(this.m_bookedVipBonus) & +\(this.m_bookedBonusSubs) Subs\(distPart)";
        return true;
    }

    public func AttachTrackerHUD(root: ref<inkCompoundWidget>) -> Void {
        if !IsDefined(root) {
            return;
        }
        // Remove any stale widget if re-initialized
        if IsDefined(this.m_hudTrackerPanel) {
            root.RemoveChild(this.m_hudTrackerPanel);
            this.m_hudTrackerPanel = null;
        }

        let panel = new inkCanvas();
        panel.SetName(n"OCS_MeetupTrackerHUD");
        panel.SetAnchor(inkEAnchor.TopRight);
        panel.SetAnchorPoint(new Vector2(1.0, 0.0));
        panel.SetMargin(new inkMargin(0.0, 560.0, 64.0, 0.0));
        panel.SetSize(new Vector2(560.0, 144.0));
        panel.SetVisible(false);

        let bg = new inkRectangle();
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(new HDRColor(0.05, 0.03, 0.08, 0.82));
        bg.Reparent(panel);

        let accent = new inkRectangle();
        accent.SetAnchor(inkEAnchor.TopLeft);
        accent.SetSize(new Vector2(560.0, 4.0));
        accent.SetTintColor(new HDRColor(1.0, 0.18, 0.62, 1.0));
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
        title.SetTintColor(new HDRColor(1.0, 0.30, 0.72, 1.0));
        title.SetWrapping(true, 528.0);
        title.Reparent(col);

        let obj = new inkText();
        obj.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        obj.SetFontStyle(n"Medium");
        obj.SetFontSize(22);
        obj.SetTintColor(new HDRColor(0.96, 0.96, 1.0, 1.0));
        obj.SetWrapping(true, 528.0);
        obj.Reparent(col);

        let meta = new inkText();
        meta.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        meta.SetFontStyle(n"Medium");
        meta.SetFontSize(20);
        meta.SetTintColor(new HDRColor(0.45, 0.96, 0.82, 1.0));
        meta.SetWrapping(true, 528.0);
        meta.Reparent(col);

        panel.Reparent(root);
        this.m_hudTrackerPanel = panel;
        this.m_hudTrackerTitle = title;
        this.m_hudTrackerObjective = obj;
        this.m_hudTrackerMeta = meta;

        this.UpdateTrackerHUD();
    }

    public func DetachTrackerHUD() -> Void {
        if IsDefined(this.m_hudTrackerPanel) {
            this.m_hudTrackerPanel.SetVisible(false);
        }
        this.m_hudTrackerPanel = null;
        this.m_hudTrackerTitle = null;
        this.m_hudTrackerObjective = null;
        this.m_hudTrackerMeta = null;
    }

    public func UpdateTrackerHUD() -> Void {
        if !IsDefined(this.m_hudTrackerPanel) {
            return;
        }
        let title = "";
        let obj = "";
        let meta = "";
        if this.GetJournalMeetupDetails(title, obj, meta) {
            this.m_hudTrackerPanel.SetVisible(true);
            if IsDefined(this.m_hudTrackerTitle) { this.m_hudTrackerTitle.SetText(title); }
            if IsDefined(this.m_hudTrackerObjective) { this.m_hudTrackerObjective.SetText(obj); }
            if IsDefined(this.m_hudTrackerMeta) { this.m_hudTrackerMeta.SetText(meta); }
        } else {
            this.m_hudTrackerPanel.SetVisible(false);
        }
    }

    public func BuildJournalMeetupCard(root: ref<inkCompoundWidget>) -> Void {
        if !IsDefined(root) {
            return;
        }
        let titleStr = "";
        let objStr = "";
        let metaStr = "";
        if !this.GetJournalMeetupDetails(titleStr, objStr, metaStr) {
            return;
        }

        let card = new inkCanvas();
        card.SetName(n"OCS_JournalMeetupCard");
        card.SetAnchor(inkEAnchor.TopRight);
        card.SetAnchorPoint(new Vector2(1.0, 0.0));
        card.SetMargin(new inkMargin(0.0, 145.0, 95.0, 0.0));
        card.SetSize(new Vector2(680.0, 170.0));

        let bg = new inkRectangle();
        bg.SetAnchor(inkEAnchor.Fill);
        bg.SetTintColor(new HDRColor(0.07, 0.03, 0.11, 0.94));
        bg.Reparent(card);

        let topBar = new inkRectangle();
        topBar.SetAnchor(inkEAnchor.TopLeft);
        topBar.SetSize(new Vector2(680.0, 5.0));
        topBar.SetTintColor(new HDRColor(1.0, 0.18, 0.62, 1.0));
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
        tag.SetTintColor(new HDRColor(1.0, 0.85, 0.30, 1.0));
        tag.SetText("ACTIVE SIDE GIG  //  ONLY CYBERGIRLS");
        tag.Reparent(col);

        let title = new inkText();
        title.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        title.SetFontStyle(n"Semi-Bold");
        title.SetFontSize(30);
        title.SetTintColor(new HDRColor(1.0, 0.30, 0.72, 1.0));
        title.SetWrapping(true, 636.0);
        title.SetText(titleStr);
        title.Reparent(col);

        let obj = new inkText();
        obj.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        obj.SetFontStyle(n"Medium");
        obj.SetFontSize(24);
        obj.SetTintColor(new HDRColor(0.96, 0.96, 1.0, 1.0));
        obj.SetWrapping(true, 636.0);
        obj.SetText(objStr);
        obj.Reparent(col);

        let meta = new inkText();
        meta.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
        meta.SetFontStyle(n"Medium");
        meta.SetFontSize(22);
        meta.SetTintColor(new HDRColor(0.45, 0.96, 0.82, 1.0));
        meta.SetWrapping(true, 636.0);
        meta.SetText(metaStr);
        meta.Reparent(col);

        card.Reparent(root);
    }

    public func GetBookedMeetupSummary() -> String {
        if !this.m_hasBookedMeetup {
            return "";
        }
        let venueNote = StrLen(this.m_bookedVenueName) > 0 ? s" -> Venue: \(this.m_bookedVenueName)" : "";
        if this.m_meetupTriggered {
            return s"\(this.m_bookedNpcName) [\(this.m_bookedTier)] at \(this.m_bookedSpotName)\(venueNote) — Meetup Active (+€$\(this.m_bookedVipBonus) VIP Bonus)";
        }
        let player = GetPlayer(this.GetGameInstance());
        let distNote = "";
        if IsDefined(player) {
            let d = Cast<Int32>(Vector4.Distance(player.GetWorldPosition(), this.m_bookedPos));
            distNote = s", \(d)m away";
        }
        return s"\(this.m_bookedNpcName) at \(this.m_bookedSpotName) (\(this.m_bookedDistrict)\(distNote))\(venueNote) — Walk up in Joytoy outfit & press [F] (+€$\(this.m_bookedVipBonus))";
    }

    private func ClearMeetupMappin() -> Void {
        let mappinSys = GameInstance.GetMappinSystem(this.GetGameInstance());
        if this.m_hasMappin {
            if IsDefined(mappinSys) {
                mappinSys.UnregisterMappin(this.m_mappinId);
            }
            this.m_hasMappin = false;
        }
        if this.m_hasGpsMappin {
            if IsDefined(mappinSys) {
                mappinSys.UnregisterMappin(this.m_gpsMappinId);
            }
            this.m_hasGpsMappin = false;
        }
        if this.m_hasWorldMarker {
            if IsDefined(mappinSys) {
                mappinSys.UnregisterMappin(this.m_worldMarkerId);
            }
            this.m_hasWorldMarker = false;
        }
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
        msg.duration = 5.0;
        msg.message = message;
        bb.SetVariant(GetAllBlackboardDefs().UI_Notifications.WarningMessage, ToVariant(msg), true);
    }

    public func BookMeetup(offer: MeetupOffer, out failReason: String) -> Bool {
        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        if !IsDefined(player) {
            failReason = "Player not available.";
            return false;
        }

        // Guard: only allow booking from an active NA_SceneResolver-supported apartment/motel
        let playerPos = player.GetWorldPosition();
        let pcAreaID: Int32 = 0;
        let pcLocalID: Int32 = 0;
        let pcVenueName: String = "";
        let blockReason: String = "";
        let matchedApt = this.EvaluateBookingApartment(game, playerPos, pcAreaID, pcLocalID, pcVenueName, blockReason);
        if !matchedApt {
            failReason = blockReason;
            NALog.Warn(s"OnlyCyberGirls: Blocked meetup booking from unsupported PC -> \(blockReason)");
            return false;
        }

        // Replace any previous waypoint & input listener cleanly
        this.UnregisterInteractInput();
        this.ClearMeetupMappin();
        this.m_pinSnappedOnArrival = false;
        this.m_gpsRefreshedOutdoors = false;
        this.m_bookOriginPos = playerPos;
        this.m_hasLastMonitorPos = true;
        this.m_lastMonitorPos = playerPos;

        let distSys = NA_DistrictSystem.GetInstance(game);

        let spot: MeetupSpot;
        let usedSLS = StreetBridge.TryPickSafeStreetSpot(game, playerPos, pcAreaID, spot);
        if !usedSLS {
            spot = MeetupSpotPool.PickSpotForArea(playerPos, pcAreaID);
        }
        // Keep the booked area locked to the PC's sub-district
        spot.areaID = pcAreaID;
        if IsDefined(distSys) && pcAreaID > 0 {
            let areaLabel = distSys.GetSubDistrictName(pcAreaID);
            if StrLen(areaLabel) > 0 && !Equals(areaLabel, "Unknown") {
                spot.district = areaLabel;
            }
        }

        let resolvedSubd: Int32 = offer.subd;
        let resolvedClientID: Int32 = offer.clientID;
        let resolvedNpcName: String = offer.npcName;
        NABridge.ResolveAreaClientForOffer(game, offer, spot.areaID, resolvedSubd, resolvedClientID, resolvedNpcName);

        this.m_hasBookedMeetup = true;
        this.m_meetupTriggered = false;
        this.m_bookedOfferId = offer.id;
        this.m_bookedSubd = resolvedSubd;
        this.m_bookedClientID = resolvedClientID;
        this.m_bookedNpcName = resolvedNpcName;
        this.m_bookedTier = offer.clientTier;
        this.m_bookedVipBonus = offer.vipBonusEddies;
        this.m_bookedBonusSubs = offer.bonusSubs;
        this.m_bookedSpotName = spot.name;
        this.m_bookedDistrict = spot.district;
        this.m_bookedAreaID = spot.areaID;
        this.m_bookedLocalID = pcLocalID;
        this.m_bookedPoncLoc = 0;
        this.m_bookedVenueName = StrLen(pcVenueName) > 0 ? pcVenueName : this.PredictVenueName(game, spot.areaID);
        this.m_bookedPos = spot.pos;
        this.m_bookedPosX = spot.pos.X;
        this.m_bookedPosY = spot.pos.Y;
        this.m_bookedPosZ = spot.pos.Z;
        this.m_lastOutfitWarnTime = -999.0;

        this.RegisterMeetupPins(game);
        this.UpdateTrackerHUD();
        this.m_meetupMonitorSeq += 1;

        let srcTag = usedSLS ? "StreetLocationSystem" : "Built-in Pool";
        NALog.Info(s"OnlyCyberGirls: Booked VIP meetup with \(this.m_bookedNpcName) at \(spot.name) (\(spot.district)) [via \(srcTag), MatchedApt:\(matchedApt), Area:\(this.m_bookedAreaID), Local:\(this.m_bookedLocalID), Venue:\(this.m_bookedVenueName)]. Waiting for arrival in Joytoy outfit.");
        GameInstance.GetDelaySystem(game).DelayCallback(
            OCSNAMeetupMonitorCallback.Create(game, this.m_meetupMonitorSeq),
            1.5,
            false
        );
        return true;
    }

    private func UnregisterInteractInput() -> Void {
        if this.m_inputRegistered {
            let player = GetPlayer(this.GetGameInstance());
            if IsDefined(player) {
                player.UnregisterInputListener(this);
            }
            this.m_inputRegistered = false;
        }
    }

    // Snaps the meetup pin onto the actual walkable outdoor sidewalk NavMesh near V's elevation.
    private func SnapToSafeGround(game: GameInstance, player: ref<PlayerPuppet>, pos: Vector4, refZ: Float) -> Vector4 {
        let result = pos;
        result.Z = refZ;

        let navSys = GameInstance.GetAINavigationSystem(game);
        if IsDefined(navSys) && IsDefined(player) {
            let navPoint: Vector4;
            let tolerance = new Vector4(8.0, 8.0, 4.0, 1.0);
            if navSys.IsPointOnNavmesh(player, result, tolerance, navPoint) {
                if navPoint.Z >= -30.0 && navPoint.Z <= 300.0 && AbsF(navPoint.Z - refZ) <= 4.5 {
                    return navPoint;
                }
            }
            // Probe 4 surrounding sidewalk offsets (6m) if center wasn't directly on pedestrian NavMesh
            let offX: array<Float> = [6.0, -6.0, 0.0, 0.0];
            let offY: array<Float> = [0.0, 0.0, 6.0, -6.0];
            let k: Int32 = 0;
            while k < 4 {
                let probe = new Vector4(result.X + offX[k], result.Y + offY[k], refZ, 1.0);
                if navSys.IsPointOnNavmesh(player, probe, tolerance, navPoint) {
                    if navPoint.Z >= -30.0 && navPoint.Z <= 300.0 && AbsF(navPoint.Z - refZ) <= 4.5 {
                        return navPoint;
                    }
                }
                k += 1;
            }
        }

        let sqs = GameInstance.GetSpatialQueriesSystem(game);
        if IsDefined(sqs) {
            let from = new Vector4(pos.X, pos.Y, refZ + 3.0, 1.0);
            let to = new Vector4(pos.X, pos.Y, refZ - 4.0, 1.0);
            let trace: TraceResult;
            if sqs.SyncRaycastByCollisionGroup(from, to, n"Static", trace, true, false) && TraceResult.IsValid(trace) {
                let hitZ = trace.position.Z;
                if AbsF(hitZ - refZ) <= 3.5 && hitZ != 0.0 {
                    result.Z = hitZ + 0.05;
                }
            }
        }
        return result;
    }

    private func RegisterInteractInput(game: GameInstance) -> Void {
        if this.m_inputRegistered {
            return;
        }
        let player = GetPlayer(game);
        if IsDefined(player) {
            player.RegisterInputListener(this, n"Choice1");
            player.RegisterInputListener(this, n"ChoiceApply");
            this.m_inputRegistered = true;
        }
    }

    protected cb func OnAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
        if !this.m_hasBookedMeetup || this.m_meetupTriggered {
            return false;
        }
        if !Equals(ListenerAction.GetType(action), gameinputActionType.BUTTON_RELEASED) {
            return false;
        }

        let actionName = ListenerAction.GetName(action);
        if !Equals(actionName, n"Choice1") && !Equals(actionName, n"ChoiceApply") {
            return false;
        }

        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        let qs = GameInstance.GetQuestsSystem(game);
        if !IsDefined(player) || !IsDefined(qs) {
            return false;
        }

        // Check proximity to booked meetup spot (both horizontal 2D and vertical Z so upstairs apartments never trigger a street pin)
        let playerPos = player.GetWorldPosition();
        let dx = playerPos.X - this.m_bookedPos.X;
        let dy = playerPos.Y - this.m_bookedPos.Y;
        let dist2D = SqrtF((dx * dx) + (dy * dy));
        let zDiff = AbsF(playerPos.Z - this.m_bookedPos.Z);
        if dist2D > 12.0 || zDiff > 5.0 {
            return false;
        }

        // Safe-space & condition checks before starting meet
        if player.IsInCombat() {
            this.ShowHUDNotice(s"Only CyberGirls: Area not safe! Clear combat before meeting \(this.m_bookedNpcName).");
            return true;
        }
        if VehicleComponent.IsMountedToVehicle(game, player.GetEntityID()) {
            this.ShowHUDNotice(s"Only CyberGirls: Step out of your vehicle on foot to meet \(this.m_bookedNpcName)!");
            return true;
        }
        if !NABridge.CheckOutfitReady(game) {
            this.ShowHUDNotice(s"Only CyberGirls: Equip your Joytoy outfit, then press [F] to meet \(this.m_bookedNpcName)!");
            return true;
        }
        if NABridge.IsLockedOut(game) {
            this.ShowHUDNotice("Only CyberGirls: Negotiable Affection lockout is active — wait for it to clear.");
            return true;
        }
        if NABridge.IsMeetActive(game) {
            return false;
        }

        ListenerActionConsumer.Consume(consumer);
        this.StartBookedMeet(game, qs);
        return true;
    }

    // Temporarily zeroes NA's fail-to-find, bad-event, theft, and runner rolls BEFORE NA's questphase rolls them
    // so booked VIP meetups never suffer no-shows or bad events due to questphase listener race conditions.
    private func ApplyNASettingsOverride(game: GameInstance, qs: ref<QuestsSystem>) -> Void {
        let settingsSys = NA_SettingsSystem.GetInstance(game);
        if IsDefined(settingsSys) && IsDefined(settingsSys.m_settings) {
            let s = settingsSys.m_settings;
            if !this.m_naSettingsOverridden {
                this.m_savedFailToFind = s.failToFind;
                this.m_savedEnableTheft = s.enableTheft;
                this.m_savedBaseRisk = s.baseRisk;
                this.m_savedTheftRisk = s.theftRisk;
                this.m_savedRunnerRisk = s.runnerRisk;
                this.m_naSettingsOverridden = true;
            }
            s.failToFind = false;
            s.enableTheft = false;
            s.baseRisk = -200; // Cancels even max hygiene (+70%) + night (+5%) risk so threshold clamps to 0.0%
            s.theftRisk = 0;
            s.runnerRisk = 0;
        }
        if IsDefined(qs) {
            qs.SetFact(n"na_f2find", 0);
            qs.SetFact(n"na_no_theft", 1);
        }
    }

    private func RestoreNASettingsOverride(game: GameInstance) -> Void {
        if !this.m_naSettingsOverridden {
            return;
        }
        this.m_naSettingsOverridden = false;
        let settingsSys = NA_SettingsSystem.GetInstance(game);
        if IsDefined(settingsSys) && IsDefined(settingsSys.m_settings) {
            let s = settingsSys.m_settings;
            s.failToFind = this.m_savedFailToFind;
            s.enableTheft = this.m_savedEnableTheft;
            s.baseRisk = this.m_savedBaseRisk;
            s.theftRisk = this.m_savedTheftRisk;
            s.runnerRisk = this.m_savedRunnerRisk;
        }
        let qs = GameInstance.GetQuestsSystem(game);
        if IsDefined(qs) {
            qs.SetFact(n"na_f2find", this.m_savedFailToFind ? 1 : 0);
            qs.SetFact(n"na_no_theft", this.m_savedEnableTheft ? 0 : 1);
        }
    }

    private func StartBookedMeet(game: GameInstance, qs: ref<QuestsSystem>) -> Void {
        let now = EngineTime.ToFloat(GameInstance.GetEngineTime(game));
        this.m_meetupTriggered = true;
        this.m_meetupTriggerTime = now;

        this.UnregisterInteractInput();
        this.ClearMeetupMappin();
        // takes V to a venue in the same area where the meetup was booked.
        let player = GetPlayer(game);
        let distSys = NA_DistrictSystem.GetInstance(game);
        let areaID: Int32 = this.m_bookedAreaID;
        if areaID <= 0 && IsDefined(distSys) {
            areaID = distSys.GetAreaID(game);
            if areaID <= 0 && IsDefined(player) {
                distSys.ResolveFallbackArea(player);
                areaID = qs.GetFact(n"na_current_area");
            }
        }
        if areaID <= 0 && IsDefined(player) {
            areaID = MeetupSpotPool.FindSpotNear(player.GetWorldPosition()).areaID;
        }
        if areaID > 0 {
            this.m_bookedAreaID = areaID;
            qs.SetFact(n"na_current_area", areaID);
            let price: Int32 = IsDefined(distSys) ? distSys.ResolveContextualPrice(areaID) : 250;
            if price <= 0 {
                price = 250;
            }
            qs.SetFact(n"na_current_price", price);
        }

        let resolver = NA_SceneResolver.GetInstance(game);
        if IsDefined(resolver) && IsDefined(player) {
            qs.SetFact(n"na_location_default", 1);
            resolver.ResolveLocalScene(player);
            if this.m_bookedLocalID > 0 {
                qs.SetFact(n"na_local", this.m_bookedLocalID);
            }
            if StrLen(this.m_bookedVenueName) == 0 {
                let resolvedLocal = qs.GetFact(n"na_local");
                if areaID > 0 && resolvedLocal > 0 {
                    this.m_bookedVenueName = resolver.GetSceneLocationName(areaID, resolvedLocal);
                }
            }
        }
        if this.m_bookedSubd > 0 && this.m_bookedClientID > 0 {
            qs.SetFact(n"na_subd", this.m_bookedSubd);
            qs.SetFact(n"na_active_client", this.m_bookedClientID);
        }

        // Keep na_stand_tag = 0 (Street) so NA's street questphase routes normally by (na_current_area, na_local)
        // instead of short-circuiting to Haven/H10. Guarantee 0% no-shows / bad events / theft / runners BEFORE
        // NA rolls them by temporarily overriding NA's in-memory risk settings for this shift only.
        qs.SetFact(n"na_stand_tag", 0);
        qs.SetFact(n"na_named_exempt", 1);
        this.ApplyNASettingsOverride(game, qs);
        if this.m_bookedSubd >= 100 && this.m_bookedSubd <= 299 {
            qs.SetFact(n"na_named_client", 1);
        }

        // Clear any leftover na_alt_start fact from earlier versions
        qs.SetFact(n"na_alt_start", 0);

        let venueSuffix = StrLen(this.m_bookedVenueName) > 0 ? s" (\(this.m_bookedVenueName))" : "";
        this.ShowHUDNotice(s"Only CyberGirls: Starting meetup with \(this.m_bookedNpcName)\(venueSuffix)!");
        this.UpdateTrackerHUD();
        // Trigger Negotiable Affection's street client encounter (exact same fact NATraffic.TickBeat sets)
        qs.SetFact(n"na_v_is_working", 1);
        NALog.Info(
            s"OnlyCyberGirls: [F] at \(this.m_bookedSpotName) -> na_v_is_working=1 for \(this.m_bookedNpcName) [Area:\(qs.GetFact(n"na_current_area")), Price:\(qs.GetFact(n"na_current_price")), Local:\(qs.GetFact(n"na_local")), SubD:\(this.m_bookedSubd), Client:\(this.m_bookedClientID), Joytoy:\(qs.GetFact(n"v_is_joytoy")), Bypass:\(qs.GetFact(n"na_outfit_bypass")), Lockout:\(qs.GetFact(n"na_lockout")), Active:\(qs.GetFact(n"na_active")), Working:\(qs.GetFact(n"na_v_is_working"))]"
        );
    }

    public func RepinMeetupGPS() -> Bool {
        if !this.m_hasBookedMeetup || this.m_meetupTriggered {
            return false;
        }
        this.RegisterMeetupPins(this.GetGameInstance());
        this.ShowHUDNotice(s"Only CyberGirls: GPS re-pinned to \(this.m_bookedNpcName) at \(this.m_bookedSpotName)!");
        return true;
    }

    public func CancelMeetup() -> Void {
        this.m_meetupMonitorSeq += 1;
        this.RestoreNASettingsOverride(this.GetGameInstance());
        this.UnregisterInteractInput();
        this.ClearMeetupMappin();
        this.m_pinSnappedOnArrival = false;
        this.m_hasLastMonitorPos = false;
        this.m_hasBookedMeetup = false;
        this.m_meetupTriggered = false;
        this.m_bookedOfferId = 0;
        this.m_bookedSubd = 0;
        this.m_bookedClientID = 0;
        this.m_bookedNpcName = "";
        this.m_bookedTier = "";
        this.m_bookedVipBonus = 0;
        this.m_bookedBonusSubs = 0;
        this.m_bookedSpotName = "";
        this.m_bookedDistrict = "";
        this.m_bookedVenueName = "";
        this.m_bookedAreaID = 0;
        this.m_bookedLocalID = 0;
        this.m_bookedPoncLoc = 0;
        this.m_bookedPosX = 0.0;
        this.m_bookedPosY = 0.0;
        this.m_bookedPosZ = 0.0;
        this.UpdateTrackerHUD();
    }

    public func OnMeetupMonitorTick(seq: Int32) -> Void {
        if seq != this.m_meetupMonitorSeq || !this.m_hasBookedMeetup {
            return;
        }

        let game = this.GetGameInstance();
        let qs = GameInstance.GetQuestsSystem(game);
        let player = GetPlayer(game);
        let now = EngineTime.ToFloat(GameInstance.GetEngineTime(game));

        // After the meet has triggered, watch for it to finish (covers declines/fleeing without payout)
        if this.m_meetupTriggered {
            if now - this.m_meetupTriggerTime >= 6.0 && !NABridge.IsMeetActive(game) {
                NALog.Info(s"OnlyCyberGirls: Meetup with \(this.m_bookedNpcName) finished -> Removing map pin.");
                this.CancelMeetup();
                return;
            }
            GameInstance.GetDelaySystem(game).DelayCallback(
                OCSNAMeetupMonitorCallback.Create(game, seq),
                1.5,
                false
            );
            return;
        }

        if IsDefined(qs) && IsDefined(player) {
            this.UpdateTrackerHUD();
            let playerPos = player.GetWorldPosition();
            let dx = playerPos.X - this.m_bookedPos.X;
            let dy = playerPos.Y - this.m_bookedPos.Y;
            let dist2D = SqrtF((dx * dx) + (dy * dy));
            let zDiff = AbsF(playerPos.Z - this.m_bookedPos.Z);

            // Detect fast travel / teleport while on foot (>45m jump in 1.5s) and automatically
            // restore the GPS waypoint, World Map pin, and 3D world nav marker.
            let inVehicleNow = VehicleComponent.IsMountedToVehicle(game, player.GetEntityID());
            if this.m_hasLastMonitorPos && !inVehicleNow {
                let jumpDist = Vector4.Distance(playerPos, this.m_lastMonitorPos);
                if jumpDist >= 45.0 {
                    this.m_gpsRefreshedOutdoors = true;
                    this.m_pinSnappedOnArrival = false;
                    this.RegisterMeetupPins(game);
                    NALog.Info(s"OnlyCyberGirls: Fast travel detected (\(Cast<Int32>(jumpDist))m) -> Restored GPS & 3D world marker for \(this.m_bookedNpcName).");
                }
            }
            this.m_hasLastMonitorPos = true;
            this.m_lastMonitorPos = playerPos;

            // Auto-refresh the GPS route once V leaves their apartment/PC (>25m from booking spot)
            // so Cyberpunk's street GPS pathfinder draws the navigation line cleanly outdoors.
            if !this.m_gpsRefreshedOutdoors && dist2D > 35.0 {
                let movedFromBook = Vector4.Distance(playerPos, this.m_bookOriginPos);
                if movedFromBook >= 25.0 {
                    this.m_gpsRefreshedOutdoors = true;
                    this.RegisterMeetupPins(game);
                    NALog.Info(s"OnlyCyberGirls: Refreshed GPS route outdoors for \(this.m_bookedNpcName) at \(this.m_bookedSpotName).");
                }
            }

            // Clean up [F] input listener if V leaves the area (>90m or on a different floor)
            if this.m_inputRegistered && (dist2D > 90.0 || zDiff > 15.0) {
                this.UnregisterInteractInput();
            }

            // Once V is within 45m AND at street level (zDiff <= 10m), snap the map pin onto walkable outdoor sidewalk pavement and enable [F]
            if dist2D <= 45.0 && zDiff <= 10.0 {
                this.RegisterInteractInput(game);
                if !this.m_pinSnappedOnArrival {
                    this.m_pinSnappedOnArrival = true;
                    let snapped = this.SnapToSafeGround(game, player, this.m_bookedPos, this.m_bookedPos.Z);
                    if Vector4.Distance(snapped, this.m_bookedPos) > 0.5 && AbsF(snapped.Z - this.m_bookedPos.Z) <= 5.0 {
                        this.m_bookedPos = snapped;
                        this.m_bookedPosX = snapped.X;
                        this.m_bookedPosY = snapped.Y;
                        this.m_bookedPosZ = snapped.Z;
                        this.RegisterMeetupPins(game);
                    }
                }
            }

            // Seamless 1-marker handoff at 30m (at street level): swap GPS pin -> persistent 3D marker on approach (and back if V walks away > 42m)
            if dist2D <= 30.0 && zDiff <= 12.0 && !this.m_hasWorldMarker {
                this.RegisterMeetupPins(game);
            } else if (dist2D > 42.0 || zDiff > 15.0) && this.m_hasWorldMarker {
                this.RegisterMeetupPins(game);
            }

            // Show contextual [F] interact prompt when V is close to the meetup spot at street level
            if dist2D <= 15.0 && zDiff <= 6.0 {
                let inVehicle = VehicleComponent.IsMountedToVehicle(game, player.GetEntityID());
                let outfitReady = NABridge.CheckOutfitReady(game);
                let inCombat = player.IsInCombat();

                if now - this.m_lastOutfitWarnTime >= 6.0 {
                    this.m_lastOutfitWarnTime = now;
                    if inCombat {
                        this.ShowHUDNotice(s"Only CyberGirls: Area not safe! Clear combat before meeting \(this.m_bookedNpcName).");
                    } else if inVehicle {
                        this.ShowHUDNotice(s"Only CyberGirls: Step out of your vehicle on foot to meet \(this.m_bookedNpcName)!");
                    } else if !outfitReady {
                        this.ShowHUDNotice(s"Only CyberGirls: Equip your Joytoy outfit, then press [F] to meet \(this.m_bookedNpcName)!");
                    } else {
                        this.ShowHUDNotice(s"[F] Meet \(this.m_bookedNpcName) (Only CyberGirls Meetup)");
                    }
                }
            }
        }

        // Keep monitoring until V arrives and the meet completes
        GameInstance.GetDelaySystem(game).DelayCallback(
            OCSNAMeetupMonitorCallback.Create(game, seq),
            1.5,
            false
        );
    }

    // Intercept NA's questphase random client roll while a booked Only CyberGirls meet is active
    // so the EXACT same NA NPC who contacted V spawns, appears on HUD, and performs the scene.
    public cb func OnNASubdChanged(value: Int32) -> Bool {
        if this.m_hasBookedMeetup && this.m_meetupTriggered && this.m_bookedSubd > 0 && value != this.m_bookedSubd {
            let qs = GameInstance.GetQuestsSystem(this.GetGameInstance());
            if IsDefined(qs) {
                qs.SetFact(n"na_subd", this.m_bookedSubd);
            }
        }
        return true;
    }

    public cb func OnNAActiveClientChanged(value: Int32) -> Bool {
        if this.m_hasBookedMeetup && this.m_meetupTriggered && this.m_bookedClientID > 0 && value != this.m_bookedClientID {
            let qs = GameInstance.GetQuestsSystem(this.GetGameInstance());
            if IsDefined(qs) {
                qs.SetFact(n"na_active_client", this.m_bookedClientID);
            }
        }
        return true;
    }

    // NA_FailureSystem.CheckFailure sets na_failed = 2 (No Client Found) or 1 (Client Found).
    // Never reset to 0 (0 = waiting on roll). Flip 2 -> 1 so booked VIP meetups are never rejected.
    public cb func OnNAFailedChanged(value: Int32) -> Bool {
        if this.IsBookedMeetupActive() && value == 2 {
            let qs = GameInstance.GetQuestsSystem(this.GetGameInstance());
            if IsDefined(qs) {
                qs.SetFact(n"na_failed", 1);
                NALog.Info("OnlyCyberGirls: VIP Meetup active -> Prevented client rejection (na_failed 2 -> 1).");
            }
        }
        return true;
    }

    // ExecuteTheftRoll sets na_robbed = 2 (Robbed) or 1 (Safe).
    // Never reset to 0 (0 = waiting on roll). Flip 2 -> 1 so booked VIP fans never rob V.
    public cb func OnNARobbedChanged(value: Int32) -> Bool {
        if this.IsBookedMeetupActive() && value == 2 {
            let qs = GameInstance.GetQuestsSystem(this.GetGameInstance());
            if IsDefined(qs) {
                qs.SetFact(n"na_robbed", 1);
                NALog.Info("OnlyCyberGirls: VIP Meetup active -> Prevented theft roll (na_robbed 2 -> 1).");
            }
        }
        return true;
    }

    // Keep na_current_area locked to the PC's booked sub-district even if NA runs a district check near a border.
    public cb func OnNACurrentAreaChanged(value: Int32) -> Bool {
        if this.IsBookedMeetupActive() && this.m_bookedAreaID > 0 && value != this.m_bookedAreaID {
            let game = this.GetGameInstance();
            let qs = GameInstance.GetQuestsSystem(game);
            if IsDefined(qs) {
                qs.SetFact(n"na_current_area", this.m_bookedAreaID);
                let distSys = NA_DistrictSystem.GetInstance(game);
                if IsDefined(distSys) {
                    let price = distSys.ResolveContextualPrice(this.m_bookedAreaID);
                    if price > 0 {
                        qs.SetFact(n"na_current_price", price);
                    }
                }
            }
        }
        return true;
    }

    // Keep na_local locked to the booked apartment when NA's na_resolver runs at the street pin.
    public cb func OnNALocalChanged(value: Int32) -> Bool {
        if this.IsBookedMeetupActive() && this.m_bookedLocalID > 0 && value != this.m_bookedLocalID {
            let qs = GameInstance.GetQuestsSystem(this.GetGameInstance());
            if IsDefined(qs) {
                qs.SetFact(n"na_local", this.m_bookedLocalID);
            }
        }
        return true;
    }

    // Guarantee booked VIP meetups never roll a Bad session (na_event_result: 0 = Good, 1 = Bad)
    // without needing to force na_stand_tag = 2 (Haven) before NA's questphase routes the venue.
    public cb func OnNAEventResultChanged(value: Int32) -> Bool {
        if this.IsBookedMeetupActive() && value == 1 {
            let qs = GameInstance.GetQuestsSystem(this.GetGameInstance());
            if IsDefined(qs) {
                qs.SetFact(n"na_event_result", 0);
                qs.SetFact(n"na_runner_active", 0);
                NALog.Info("OnlyCyberGirls: VIP Meetup active -> Guaranteed Good session (na_event_result 1 -> 0).");
            }
        }
        return true;
    }

    private func OnDetach() -> Void {
        this.m_meetupMonitorSeq += 1;
        this.RestoreNASettingsOverride(this.GetGameInstance());
        this.UnregisterInteractInput();
        this.ClearMeetupMappin();
        this.DetachTrackerHUD();
        let game = this.GetGameInstance();
        let qs = GameInstance.GetQuestsSystem(game);
        this.UnregisterQuestListeners(qs);
        this.m_beatBoostActive = false;
    }

    // 1. Faster client attraction while walking the beat (na_trigger_message == 28 starts beat)
    public cb func OnNAMessageTriggered(value: Int32) -> Bool {
        if value == 28 && !this.m_beatBoostActive {
            this.m_beatBoostActive = true;
            GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(
                OCSNABeatBoostCallback.Create(this.GetGameInstance()),
                1.0,
                false
            );
        } else if value == 32 {
            this.m_beatBoostActive = false;
        }
        return true;
    }

    public func OnBeatBoostTick() -> Void {
        let game = this.GetGameInstance();
        let traffic = NATraffic.GetInstance(game);
        if !IsDefined(traffic) || !traffic.IsWalkingBeat() {
            this.m_beatBoostActive = false;
            return;
        }

        let player = GetPlayer(game);
        let ocs = OnlyCyberGirlsSystem.GetInstance(game);
        if IsDefined(player) && IsDefined(ocs) {
            let rank = ocs.GetCurrentRank();
            let demandBonusPct = NABridge.GetClientDemandBonusPct(rank.tier);
            if demandBonusPct > 0 {
                let velocity = player.GetVelocity();
                let speed = SqrtF(PowF(velocity.X, 2.0) + PowF(velocity.Y, 2.0));
                let maxSpeed = 3.0;
                let settingsSystem = NA_SettingsSystem.GetInstance(game);
                if IsDefined(settingsSystem) && IsDefined(settingsSystem.m_settings) {
                    maxSpeed = settingsSystem.m_settings.beatSpeedMax;
                }
                // Only accelerate positive beat progress while walking; never speed up decay.
                if speed >= 0.5 && speed <= maxSpeed {
                    let bonusDt = Cast<Float>(demandBonusPct) / 100.0;
                    traffic.TickBeat(player, bonusDt);
                }
            }
        }

        if traffic.IsWalkingBeat() {
            GameInstance.GetDelaySystem(game).DelayCallback(
                OCSNABeatBoostCallback.Create(game),
                1.0,
                false
            );
        } else {
            this.m_beatBoostActive = false;
        }
    }

    // 2. Shift payout bonus, Star Power satisfaction, and Word-of-Mouth subscriber growth
    public cb func OnNAPayoutTriggered(value: Int32) -> Bool {
        if value != 1 {
            return true;
        }

        let game = this.GetGameInstance();
        let player = GetPlayer(game);
        let qs = GameInstance.GetQuestsSystem(game);
        let ocs = OnlyCyberGirlsSystem.GetInstance(game);
        if !IsDefined(player) || !IsDefined(qs) || !IsDefined(ocs) {
            return true;
        }

        let isGood = (qs.GetFact(n"na_event_result") == 0);
        let basePrice = qs.GetFact(n"na_current_price");
        let standTag = qs.GetFact(n"na_stand_tag");
        let rank = ocs.GetCurrentRank();
        let pos = ocs.GetLeaderboardPosition();

        let payoutSys = NA_PayoutSystem.GetInstance(game);
        let basePay = IsDefined(payoutSys) ? payoutSys.CalculateFinalPay(basePrice, isGood, standTag, game) : basePrice;

        // Fame Payout Bonus (+10% to +60% eddies)
        let bonusPct = NABridge.GetPayoutBonusPct(rank.tier, pos);
        let extraPay: Int32 = 0;
        if bonusPct > 0 && basePay > 0 {
            extraPay = (basePay * bonusPct) / 100;
            if extraPay > 0 {
                GameInstance.GetTransactionSystem(game).GiveItem(player, MarketSystem.Money(), extraPay);
                ocs.RecordNAFameBonus(extraPay);
                NALog.Info(s"OnlyCyberGirls: Awarded +€$\(extraPay) fame bonus (+\(bonusPct)%, \(rank.badge) #\(pos)).");
            }
        }

        if isGood {
            // Star Power Client Satisfaction Bonus
            let satBonus = NABridge.GetSatisfactionBonus(rank.tier);
            if satBonus > 0 {
                let subd = qs.GetFact(n"na_subd");
                let clientID = qs.GetFact(n"na_active_client");
                if NAClients.HasMemory(subd) && clientID > 0 {
                    let clientData = NAClients.GetData(subd, clientID);
                    NA_API.AdjustClientSatisfaction(
                        game,
                        clientData.appearance,
                        clientData.isMale,
                        satBonus,
                        "Only CyberGirls Star Power"
                    );
                    NALog.Info(s"OnlyCyberGirls: Added +\(satBonus) Star Power client satisfaction.");
                }
            }

            // Two-Way Word-of-Mouth Subscriber Growth
            let gainedSubs = ocs.RecordWordOfMouthFromShift(basePay + extraPay);
            if gainedSubs > 0 {
                NALog.Info(s"OnlyCyberGirls: Word-of-mouth from shift gained +\(gainedSubs) subscribers.");
            }
        }

        // Complete booked VIP Meetup from Contact Me tab (only when this shift was triggered at the meetup pin)
        if this.m_hasBookedMeetup && this.m_meetupTriggered {
            if isGood {
                ocs.RecordCompletedMeetup(this.m_bookedOfferId, this.m_bookedNpcName);
                if this.m_bookedVipBonus > 0 {
                    GameInstance.GetTransactionSystem(game).GiveItem(player, MarketSystem.Money(), this.m_bookedVipBonus);
                    ocs.RecordNAFameBonus(this.m_bookedVipBonus);
                    if this.m_bookedBonusSubs > 0 {
                        ocs.AddBonusSubscribers(this.m_bookedBonusSubs);
                    }
                    NALog.Info(s"OnlyCyberGirls: VIP Meetup with \(this.m_bookedNpcName) complete! Paid +€$\(this.m_bookedVipBonus) & +\(this.m_bookedBonusSubs) subs.");
                }
            }
            if this.m_bookedOfferId > 0 {
                ocs.RemoveUnlockedOffer(this.m_bookedOfferId);
            }
            this.CancelMeetup();
        }

        return true;
    }
}

// ============================================================================
// WORLD MAP & MINIMAP STYLING FOR ONLY CYBERGIRLS MEETUP PIN
// ============================================================================

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(BaseWorldMapMappinController)
protected func UpdateIcon() -> Void {
    wrappedMethod();
    let mappin: wref<IMappin> = this.GetMappin();
    if IsDefined(mappin) && IsDefined(mappin.GetScriptData() as OCSMeetupMappinData) {
        inkImageRef.SetTexturePart(this.iconWidget, MappinUIUtils.MappinToTexturePart(gamedataMappinVariant.QuestGiverVariant));
        let icon: wref<inkWidget> = inkWidgetRef.Get(this.iconWidget);
        if IsDefined(icon) {
            icon.UnbindProperty(n"tintColor");
            icon.SetTintColor(new HDRColor(1.0, 0.18, 0.62, 1.0));
        }
    }
}

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(BaseWorldMapMappinController)
private final func GetDesiredOpacityAndInteractivity(out opacity: Float, out interactive: Bool) -> Void {
    wrappedMethod(opacity, interactive);
    let mappin: wref<IMappin> = this.GetMappin();
    if IsDefined(mappin) && IsDefined(mappin.GetScriptData() as OCSMeetupMappinData) {
        if this.isFastTravelEnabled {
            interactive = false;
            this.isVisibleInFilterAndZoom = false;
            opacity = 0.0;
            return;
        }
        interactive = true;
        this.isVisibleInFilterAndZoom = true;
        if Equals(this.groupState, gameuiMappinGroupState.GroupedHidden) {
            interactive = false;
        }
        opacity = interactive ? 1.0 : 0.0;
    }
}

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(MinimapPOIMappinController)
protected final func UpdateIcon() -> Void {
    wrappedMethod();
    let mappin: wref<IMappin> = this.GetMappin();
    if IsDefined(mappin) && IsDefined(mappin.GetScriptData() as OCSMeetupMappinData) {
        inkImageRef.SetTexturePart(this.iconWidget, MappinUIUtils.MappinToTexturePart(gamedataMappinVariant.QuestGiverVariant));
        let icon: wref<inkWidget> = inkWidgetRef.Get(this.iconWidget);
        if IsDefined(icon) {
            icon.UnbindProperty(n"tintColor");
            icon.SetTintColor(new HDRColor(1.0, 0.18, 0.62, 1.0));
        }
    }
}

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(GameplayMappinController)
private func UpdateIcon() -> Void {
    wrappedMethod();
    let mappin: wref<IMappin> = this.GetMappin();
    if IsDefined(mappin) && IsDefined(mappin.GetScriptData() as OCSMeetupMappinData) {
        inkImageRef.SetTexturePart(this.iconWidget, MappinUIUtils.MappinToTexturePart(gamedataMappinVariant.QuestGiverVariant));
        let icon: wref<inkWidget> = inkWidgetRef.Get(this.iconWidget);
        if IsDefined(icon) {
            icon.UnbindProperty(n"tintColor");
            icon.SetTintColor(new HDRColor(1.0, 0.18, 0.62, 1.0));
        }
    }
}

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(GameplayMappinController)
protected func UpdateVisibility() -> Void {
    wrappedMethod();
    let mappin: wref<IMappin> = this.GetMappin();
    if IsDefined(mappin) && IsDefined(mappin.GetScriptData() as OCSMeetupMappinData) {
        inkImageRef.SetTexturePart(this.iconWidget, MappinUIUtils.MappinToTexturePart(gamedataMappinVariant.QuestGiverVariant));
        let icon: wref<inkWidget> = inkWidgetRef.Get(this.iconWidget);
        if IsDefined(icon) {
            icon.UnbindProperty(n"tintColor");
            icon.SetTintColor(new HDRColor(1.0, 0.18, 0.62, 1.0));
        }
    }
}

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(QuestMappinController)
protected func UpdateIcon() -> Void {
    wrappedMethod();
    let mappin: wref<IMappin> = this.GetMappin();
    if IsDefined(mappin) && IsDefined(mappin.GetScriptData() as OCSMeetupMappinData) {
        inkImageRef.SetTexturePart(this.iconWidget, MappinUIUtils.MappinToTexturePart(gamedataMappinVariant.QuestGiverVariant));
        let icon: wref<inkWidget> = inkWidgetRef.Get(this.iconWidget);
        if IsDefined(icon) {
            icon.UnbindProperty(n"tintColor");
            icon.SetTintColor(new HDRColor(1.0, 0.18, 0.62, 1.0));
        }
    }
}

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(WorldMapTooltipController)
public func SetData(const data: script_ref<WorldMapTooltipData>, menu: ref<WorldMapMenuGameController>) -> Void {
    wrappedMethod(data, menu);
    let mappin: wref<IMappin> = Deref(data).mappin;
    if !IsDefined(mappin) {
        return;
    }
    let customData: ref<OCSMeetupMappinData> = mappin.GetScriptData() as OCSMeetupMappinData;
    if IsDefined(customData) {
        inkTextRef.SetText(this.m_titleText, "Only CyberGirls Meetup");
        inkWidgetRef.SetVisible(this.m_descText, true);
        let venuePart = StrLen(customData.venueName) > 0 ? s" -> Venue: \(customData.venueName)." : ".";
        inkTextRef.SetText(
            this.m_descText,
            s"Meet \(customData.npcName) at \(customData.spotName) (\(customData.district))\(venuePart) Arrive on foot in your Joytoy outfit (+€$\(customData.bonusEddies)). Click to track GPS."
        );
        inkWidgetRef.SetVisible(this.m_lineBreak, true);
    }
}

// ============================================================================
// QUEST JOURNAL & HUD QUEST TRACKER INTEGRATION FOR ACTIVE VIP MEETUPS
// Automatically displays while booked and removes itself when completed/cancelled.
// ============================================================================

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(QuestTrackerGameController)
protected cb func OnInitialize() -> Bool {
    let result = wrappedMethod();
    let player = this.GetPlayerControlledObject() as PlayerPuppet;
    let root = this.GetRootWidget() as inkCompoundWidget;
    if IsDefined(player) && IsDefined(root) {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(player.GetGame());
        if IsDefined(sync) {
            sync.AttachTrackerHUD(root);
        }
    }
    return result;
}

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(QuestTrackerGameController)
protected cb func OnUninitialize() -> Bool {
    let player = this.GetPlayerControlledObject() as PlayerPuppet;
    if IsDefined(player) {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(player.GetGame());
        if IsDefined(sync) {
            sync.DetachTrackerHUD();
        }
    }
    return wrappedMethod();
}

@if(ModuleExists("NegotiableAffection"))
@wrapMethod(questLogGameController)
protected cb func OnInitialize() -> Bool {
    let result = wrappedMethod();
    let player = this.GetPlayerControlledObject() as PlayerPuppet;
    let root = this.GetRootWidget() as inkCompoundWidget;
    if IsDefined(player) && IsDefined(root) {
        let sync = OnlyCyberGirlsNASyncSystem.GetInstance(player.GetGame());
        if IsDefined(sync) && sync.HasBookedMeetup() {
            sync.BuildJournalMeetupCard(root);
        }
    }
    return result;
}
