module OnlyCyberGirls.Integrations

import OnlyCyberGirls.Data.*

@if(ModuleExists("StreetLogger.System"))
import StreetLogger.System.*

@if(ModuleExists("StreetLogger.System"))
import StreetLogger.Data.*

// Optional integration with StreetLocationSystem (Scream81, v1.6+).
// When installed, uses Night City's surveyed street junctions & sidewalks for
// safe outdoor meetup placement and real street/crossroad names.
// When not installed, falls back seamlessly to MeetupSpotPool's built-in spots.
public class StreetBridge {

@if(ModuleExists("StreetLogger.System"))
    public static func IsInstalled() -> Bool {
        return true;
    }

@if(!ModuleExists("StreetLogger.System"))
    public static func IsInstalled() -> Bool {
        return false;
    }

    private static func IsUnsafeRoadName(name: String) -> Bool {
        if StrLen(name) == 0 {
            return true;
        }
        if StrContains(name, "Highway")
            || StrContains(name, "Freeway")
            || StrContains(name, "Expressway")
            || StrContains(name, "Express")
            || StrContains(name, "Ramp")
            || StrContains(name, "Loop")
            || StrContains(name, "Interstate")
            || StrContains(name, "NCART")
            || StrContains(name, "Tunnel")
            || StrContains(name, "Overpass")
            || StrContains(name, "Off-Ramp")
            || StrContains(name, "On-Ramp")
            || StrContains(name, "Bridge")
            || StrContains(name, "Skyway")
            || StrContains(name, "Flyover")
            || StrContains(name, "Viaduct")
        {
            return true;
        }
        return false;
    }

    private static func IsValidSubName(name: String) -> Bool {
        return StrLen(name) > 0 && !Equals(name, "Unknown");
    }

    private static func GetExpectedSubDistrictForArea(areaID: Int32) -> String {
        switch areaID {
            case 1: return "Northside";
            case 2: return "Kabuki";
            case 3: return "Little China";
            case 4: return "Arasaka Waterfront";
            case 5: return "Japantown";
            case 6: return "Charter Hill";
            case 7: return "North Oak";
            case 8: return "Downtown";
            case 9: return "Corpo Plaza";
            case 10: return "The Glen";
            case 11: return "Wellsprings";
            case 12: return "Vista del Rey";
            case 13: return "Arroyo";
            case 14: return "Rancho Coronado";
            case 15: return "Coastview";
            case 16: return "West Wind Estate";
            case 17: return "Dogtown";
            case 18: return "Badlands";
            default: return "";
        }
    }

@if(ModuleExists("StreetLogger.System"))
    // Steps perpendicular off the road centerline onto a pedestrian sidewalk / safe walkable NavMesh area.
    // Note: StreetLocationSystem marks sidewalks outside the driving lane as isOffRoad=true,
    // so we filter by !isIndoor (NOT !isOffRoad) when stepping onto the curb/sidewalk.
    private static func ResolveSidewalkPosition(
        game: GameInstance,
        player: ref<PlayerPuppet>,
        streetSys: ref<StreetLocationSystem>,
        centerPos: Vector4,
        refPos: Vector4,
        out outSafePos: Vector4
    ) -> Bool {
        let dirToRef = refPos - centerPos;
        dirToRef.Z = 0.0;
        let normDir = new Vector4(1.0, 0.0, 0.0, 0.0);
        if Vector4.LengthSquared(dirToRef) > 0.01 {
            normDir = Vector4.Normalize(dirToRef);
        }
        let perp = new Vector4(-normDir.Y, normDir.X, 0.0, 0.0);
        let navSys = GameInstance.GetAINavigationSystem(game);
        let hasNav = IsDefined(navSys) && IsDefined(player);
        let navTol = new Vector4(5.0, 5.0, 4.5, 1.0);

        let fallbackFound = false;
        let fallbackPos = centerPos;

        // Probe sidewalk curb distances (5.5m, 7.5m, 9.5m, 4.0m) on both sides of the street
        let dists: array<Float>;
        ArrayPush(dists, 5.5);
        ArrayPush(dists, 7.5);
        ArrayPush(dists, 9.5);
        ArrayPush(dists, 4.0);

        let i: Int32 = 0;
        while i < ArraySize(dists) {
            let d = dists[i];
            let sIdx: Int32 = 0;
            while sIdx < 2 {
                let sign: Float = (sIdx == 0) ? 1.0 : -1.0;
                let cand = new Vector4(
                    centerPos.X + (perp.X * d * sign) + (normDir.X * 3.0),
                    centerPos.Y + (perp.Y * d * sign) + (normDir.Y * 3.0),
                    centerPos.Z,
                    1.0
                );
                let cLoc = streetSys.GetLocationAtPosition(cand);
                if !cLoc.isIndoor {
                    if !fallbackFound {
                        fallbackFound = true;
                        fallbackPos = cand;
                    }
                    if hasNav {
                        let navPoint: Vector4;
                        if navSys.IsPointOnNavmesh(player, cand, navTol, navPoint) {
                            if navPoint.Z >= -20.0 && navPoint.Z <= 220.0 && AbsF(navPoint.Z - centerPos.Z) <= 4.5 {
                                let nLoc = streetSys.GetLocationAtPosition(navPoint);
                                if !nLoc.isIndoor {
                                    outSafePos = navPoint;
                                    return true;
                                }
                            }
                        }
                    }
                }
                sIdx += 1;
            }
            i += 1;
        }

        if fallbackFound {
            outSafePos = fallbackPos;
            return true;
        }
        return false;
    }

@if(ModuleExists("StreetLogger.System"))
    public static func TryPickSafeStreetSpot(
        game: GameInstance,
        playerPos: Vector4,
        preferredAreaID: Int32,
        out outSpot: MeetupSpot
    ) -> Bool {
        let streetSys = StreetLocationSystem.GetInstance(game);
        if !IsDefined(streetSys) {
            return false;
        }
        let player = GetPlayer(game);

        // When booking from a high-rise apartment (e.g. H10 at Z=123m), drop the search Z
        // to street level so 3D junction/street queries find real sidewalks right outside.
        let searchPos = playerPos;
        let nearFallback = MeetupSpotPool.FindSpotNear(playerPos);
        if AbsF(playerPos.Z - nearFallback.pos.Z) > 15.0 {
            searchPos.Z = nearFallback.pos.Z;
        }

        let targetSub = StreetBridge.GetExpectedSubDistrictForArea(preferredAreaID);
        if !StreetBridge.IsValidSubName(targetSub) {
            let playerLoc = streetSys.GetLocationAtPosition(searchPos);
            if StreetBridge.IsValidSubName(playerLoc.subDistrict) {
                targetSub = playerLoc.subDistrict;
            }
        }

        // 1. Prefer real street junctions inside the booking apartment's sub-district (50m-320m away)
        let junctions = streetSys.GetJunctionsNear(searchPos, 320.0);
        let sameSubCandidates: array<ref<StreetJunction>>;

        for j in junctions {
            if IsDefined(j)
                && !StreetBridge.IsUnsafeRoadName(j.streetA)
                && !StreetBridge.IsUnsafeRoadName(j.streetB)
            {
                let jPos = j.position;
                if jPos.Z >= -10.0 && jPos.Z <= 200.0 {
                    let dx = jPos.X - searchPos.X;
                    let dy = jPos.Y - searchPos.Y;
                    let dist2D = SqrtF((dx * dx) + (dy * dy));
                    if dist2D >= 50.0 && dist2D <= 320.0 {
                        let loc = streetSys.GetLocationAtPosition(jPos);
                        if !loc.isIndoor {
                            if !StreetBridge.IsValidSubName(targetSub)
                                || Equals(loc.subDistrict, targetSub)
                                || StrContains(loc.subDistrict, targetSub)
                                || StrContains(targetSub, loc.subDistrict)
                            {
                                ArrayPush(sameSubCandidates, j);
                            }
                        }
                    }
                }
            }
        }

        let candCount = ArraySize(sameSubCandidates);
        if candCount > 0 {
            let tries: Int32 = 0;
            let maxTries = Min(candCount, 8);
            while tries < maxTries {
                let pickedJunction = sameSubCandidates[RandRange(0, candCount)];
                if IsDefined(pickedJunction) {
                    let jPos = pickedJunction.position;
                    let safePos: Vector4;
                    if StreetBridge.ResolveSidewalkPosition(game, player, streetSys, jPos, searchPos, safePos) {
                        let loc = streetSys.GetLocationAtPosition(safePos);
                        let shortA = streetSys.FormatShort(pickedJunction.streetA);
                        let shortB = streetSys.FormatShort(pickedJunction.streetB);
                        outSpot.name = s"\(shortA) & \(shortB)";
                        outSpot.district = StreetBridge.IsValidSubName(loc.subDistrict)
                            ? loc.subDistrict
                            : (StreetBridge.IsValidSubName(targetSub) ? targetSub : "Night City");
                        outSpot.areaID = preferredAreaID;
                        outSpot.pos = safePos;
                        return true;
                    }
                }
                tries += 1;
            }
        }

        // 2. Fallback to nearby street spline nodes if no junctions are in range
        let streets = streetSys.GetNearbyStreets(searchPos, 280.0);
        let safeStreets: array<String>;
        for st in streets {
            if !StreetBridge.IsUnsafeRoadName(st) {
                ArrayPush(safeStreets, st);
            }
        }

        if ArraySize(safeStreets) > 0 {
            let sTries: Int32 = 0;
            let maxSTries = Min(ArraySize(safeStreets), 5);
            while sTries < maxSTries {
                let chosenStreet = safeStreets[RandRange(0, ArraySize(safeStreets))];
                let probeRef = new Vector4(
                    searchPos.X + RandRangeF(-130.0, 130.0),
                    searchPos.Y + RandRangeF(-130.0, 130.0),
                    searchPos.Z,
                    1.0
                );
                let stPos = streetSys.GetClosestPositionOnStreet(chosenStreet, probeRef);
                if stPos.W > 0.0 && stPos.Z >= -10.0 && stPos.Z <= 200.0 {
                    let stLoc = streetSys.GetLocationAtPosition(stPos);
                    if !stLoc.isIndoor
                        && (!StreetBridge.IsValidSubName(targetSub)
                            || Equals(stLoc.subDistrict, targetSub)
                            || StrContains(stLoc.subDistrict, targetSub))
                    {
                        let sidewalkPos: Vector4;
                        if StreetBridge.ResolveSidewalkPosition(game, player, streetSys, stPos, searchPos, sidewalkPos) {
                            outSpot.name = streetSys.FormatShort(chosenStreet);
                            outSpot.district = StreetBridge.IsValidSubName(stLoc.subDistrict)
                                ? stLoc.subDistrict
                                : (StreetBridge.IsValidSubName(targetSub) ? targetSub : "Night City");
                            outSpot.areaID = preferredAreaID;
                            outSpot.pos = sidewalkPos;
                            return true;
                        }
                    }
                }
                sTries += 1;
            }
        }

        return false;
    }

@if(!ModuleExists("StreetLogger.System"))
    public static func TryPickSafeStreetSpot(
        game: GameInstance,
        playerPos: Vector4,
        preferredAreaID: Int32,
        out outSpot: MeetupSpot
    ) -> Bool {
        return false;
    }

@if(ModuleExists("StreetLogger.System"))
    public static func ResolveSpotLabel(
        game: GameInstance,
        pos: Vector4,
        fallbackName: String,
        fallbackDistrict: String,
        out outName: String,
        out outDistrict: String
    ) -> Void {
        outName = fallbackName;
        outDistrict = fallbackDistrict;
        let streetSys = StreetLocationSystem.GetInstance(game);
        if !IsDefined(streetSys) {
            return;
        }
        let loc = streetSys.GetLocationAtPosition(pos);
        if StrLen(loc.streetNameShort) > 0 && !Equals(loc.streetNameShort, "Unknown") {
            if StrLen(loc.crossroadShort) > 0 && !Equals(loc.crossroadShort, "Unknown") && !Equals(loc.crossroadShort, loc.streetNameShort) {
                outName = s"\(loc.streetNameShort) & \(loc.crossroadShort)";
            } else {
                outName = loc.streetNameShort;
            }
        }
        if StrLen(loc.subDistrict) > 0 && !Equals(loc.subDistrict, "Unknown") {
            outDistrict = loc.subDistrict;
        }
    }

@if(!ModuleExists("StreetLogger.System"))
    public static func ResolveSpotLabel(
        game: GameInstance,
        pos: Vector4,
        fallbackName: String,
        fallbackDistrict: String,
        out outName: String,
        out outDistrict: String
    ) -> Void {
        outName = fallbackName;
        outDistrict = fallbackDistrict;
    }
}
