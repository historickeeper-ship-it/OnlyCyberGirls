module OnlyCyberGirls.Data

public struct MeetupSpot {
    public let name: String;
    public let district: String;
    public let areaID: Int32;
    public let pos: Vector4;
}

public class MeetupSpotPool {
    public static func GetAllSpots() -> array<MeetupSpot> {
        let spots: array<MeetupSpot>;

        // Street-level outdoor meetup coordinates mapped to Negotiable Affection AreaIDs (1-18)
        // Area 1: Northside (Watson)
        ArrayPush(spots, MeetupSpotPool.Make("Northside Street Corner", "Northside", 1, -1676.72, 2044.28, 18.20));
        ArrayPush(spots, MeetupSpotPool.Make("Northside Docks Road", "Northside", 1, -1953.16, 2750.25, 7.20));
        // Area 2: Kabuki (Watson)
        ArrayPush(spots, MeetupSpotPool.Make("Kabuki Streetfront", "Kabuki", 2, -1245.94, 1974.01, 12.04));
        ArrayPush(spots, MeetupSpotPool.Make("Kabuki Market Road", "Kabuki", 2, -1182.01, 1564.98, 22.91));
        // Area 3: Little China (Watson)
        ArrayPush(spots, MeetupSpotPool.Make("Little China Alley", "Little China", 3, -1569.06, 1108.72, 17.18));
        ArrayPush(spots, MeetupSpotPool.Make("Little China Street", "Little China", 3, -1595.86, 1240.21, 9.09));
        ArrayPush(spots, MeetupSpotPool.Make("Little China Waterfront", "Little China", 3, -2002.26, 1628.71, 9.10));
        // Area 4: Arasaka Waterfront (Watson)
        ArrayPush(spots, MeetupSpotPool.Make("Arasaka Waterfront Pier", "Arasaka Waterfront", 4, -1980.20, 2113.35, 8.72));
        ArrayPush(spots, MeetupSpotPool.Make("Arasaka Docks Street", "Arasaka Waterfront", 4, -2207.43, 1736.61, 20.00));

        // Area 5: Japantown (Westbrook)
        ArrayPush(spots, MeetupSpotPool.Make("Japantown Street", "Japantown", 5, -783.23, 996.36, 12.20));
        ArrayPush(spots, MeetupSpotPool.Make("Jig-Jig Street", "Japantown", 5, -654.40, 845.70, 19.06));
        // Area 6: Charter Hill (Westbrook)
        ArrayPush(spots, MeetupSpotPool.Make("Charter Hill Street", "Charter Hill", 6, -330.06, -47.27, 7.22));
        ArrayPush(spots, MeetupSpotPool.Make("Charter Hill South Road", "Charter Hill", 6, -192.31, -280.53, 6.85));
        ArrayPush(spots, MeetupSpotPool.Make("Charter Hill Promenade", "Charter Hill", 6, -57.22, -49.42, 7.17));
        // Area 7: North Oak (Westbrook)
        ArrayPush(spots, MeetupSpotPool.Make("North Oak Hills Road", "North Oak", 7, 282.84, 801.34, 146.41));
        ArrayPush(spots, MeetupSpotPool.Make("North Oak Ridge", "North Oak", 7, 222.26, 1076.99, 200.58));

        // Area 8: Downtown (City Center)
        ArrayPush(spots, MeetupSpotPool.Make("Downtown Marina Street", "Downtown", 8, -2115.13, 260.09, 7.89));
        ArrayPush(spots, MeetupSpotPool.Make("Downtown Waterfront", "Downtown", 8, -1859.68, 674.89, 10.70));
        ArrayPush(spots, MeetupSpotPool.Make("Downtown Plaza Road", "Downtown", 8, -1629.73, 400.05, 14.11));
        // Area 9: Corpo Plaza (City Center)
        ArrayPush(spots, MeetupSpotPool.Make("Corpo Plaza Street", "Corpo Plaza", 9, -1608.54, 351.69, 8.14));
        ArrayPush(spots, MeetupSpotPool.Make("Corpo Plaza North Road", "Corpo Plaza", 9, -1520.68, 692.78, 8.88));
        ArrayPush(spots, MeetupSpotPool.Make("Corpo Plaza South", "Corpo Plaza", 9, -1447.89, 43.98, 16.13));

        // Area 10: The Glen (Heywood)
        ArrayPush(spots, MeetupSpotPool.Make("The Glen Street", "The Glen", 10, -1523.93, -996.13, 9.08));
        ArrayPush(spots, MeetupSpotPool.Make("The Glen Backstreet", "The Glen", 10, -1578.14, -1062.29, 9.25));
        ArrayPush(spots, MeetupSpotPool.Make("The Glen East Ave", "The Glen", 10, -1327.78, -1003.42, 12.34));
        // Area 11: Wellsprings (Heywood)
        ArrayPush(spots, MeetupSpotPool.Make("Wellsprings Boardwalk", "Wellsprings", 11, -2252.65, -1150.03, 11.73));
        ArrayPush(spots, MeetupSpotPool.Make("Wellsprings Pier", "Wellsprings", 11, -2199.96, -780.86, 8.85));
        // Area 12: Vista del Rey (Heywood)
        ArrayPush(spots, MeetupSpotPool.Make("Vista del Rey Street", "Vista del Rey", 12, -885.06, 134.15, 7.29));
        ArrayPush(spots, MeetupSpotPool.Make("Vista del Rey Crossing", "Vista del Rey", 12, -923.71, 105.70, 7.31));

        // Area 13: Arroyo (Santo Domingo — safe public spots)
        ArrayPush(spots, MeetupSpotPool.Make("Dew Drop Inn Street", "Arroyo", 13, -555.99, -816.86, 8.19));
        ArrayPush(spots, MeetupSpotPool.Make("Arroyo Street Corner", "Arroyo", 13, -694.61, -920.01, 7.38));
        // Area 14: Rancho Coronado (Santo Domingo)
        ArrayPush(spots, MeetupSpotPool.Make("Rancho Coronado Street", "Rancho Coronado", 14, 365.21, -1689.09, 9.52));
        ArrayPush(spots, MeetupSpotPool.Make("Rancho Coronado South", "Rancho Coronado", 14, 436.22, -2147.12, 14.59));

        // Area 15: Coastview (Pacifica — boardwalk/pier)
        ArrayPush(spots, MeetupSpotPool.Make("Pacifica Pier Street", "Coastview", 15, -1934.07, -1672.09, 12.94));
        ArrayPush(spots, MeetupSpotPool.Make("Coastview Strip", "Coastview", 15, -2046.03, -1903.93, 11.79));
        // Area 16: West Wind Estate (Pacifica)
        ArrayPush(spots, MeetupSpotPool.Make("West Wind Estate Street", "West Wind Estate", 16, -2635.60, -2476.47, 35.00));

        // Area 17: Dogtown (Phantom Liberty)
        ArrayPush(spots, MeetupSpotPool.Make("Dogtown Stadium Road", "Dogtown", 17, -2405.66, -2692.13, 22.83));
        ArrayPush(spots, MeetupSpotPool.Make("Dogtown Luxor Heights", "Dogtown", 17, -1877.51, -2460.40, 35.68));
        ArrayPush(spots, MeetupSpotPool.Make("Dogtown Longshore Stacks", "Dogtown", 17, -1375.80, -2122.77, 70.03));

        // Area 18: Badlands
        ArrayPush(spots, MeetupSpotPool.Make("Badlands Sunset Motel Road", "Badlands", 18, 1662.87, -792.12, 49.83));
        ArrayPush(spots, MeetupSpotPool.Make("Badlands East Pulloff", "Badlands", 18, 1489.77, -1382.61, 51.24));

        return spots;
    }

    private static func Make(name: String, district: String, areaID: Int32, x: Float, y: Float, z: Float) -> MeetupSpot {
        let s: MeetupSpot;
        s.name = name;
        s.district = district;
        s.areaID = areaID;
        // Step ~28m off Fast Travel Dataterm centers so fallback pins never overlap blue travel icons
        // (arrival SnapPinToGround snaps the pin onto the exact pedestrian sidewalk NavMesh).
        let angle = Cast<Float>((areaID * 47) % 360) * 0.01745329;
        let offX = CosF(angle) * 28.0;
        let offY = SinF(angle) * 28.0;
        s.pos = new Vector4(x + offX, y + offY, z, 1.0);
        return s;
    }

    public static func FindSpotNear(pos: Vector4) -> MeetupSpot {
        let all = MeetupSpotPool.GetAllSpots();
        let best = all[0];
        let bestDist: Float = 999999.0;
        for s in all {
            let d = Vector4.Distance(pos, s.pos);
            if d < bestDist {
                bestDist = d;
                best = s;
            }
        }
        return best;
    }

    private static func Dist2D(a: Vector4, b: Vector4) -> Float {
        let dx = a.X - b.X;
        let dy = a.Y - b.Y;
        return SqrtF((dx * dx) + (dy * dy));
    }

    // Picks a street-level meetup spot in the exact same NA-supported area V is in (if available),
    // preferring spots at least 60m away horizontally (2D) so tall apartments never pick a spot right under them.
    public static func PickSpotForArea(playerPos: Vector4, preferredAreaID: Int32) -> MeetupSpot {
        let all = MeetupSpotPool.GetAllSpots();

        if preferredAreaID > 0 {
            let areaFar: array<MeetupSpot>;
            let areaAny: array<MeetupSpot>;
            for s in all {
                if s.areaID == preferredAreaID {
                    ArrayPush(areaAny, s);
                    if MeetupSpotPool.Dist2D(playerPos, s.pos) >= 60.0 {
                        ArrayPush(areaFar, s);
                    }
                }
            }
            if ArraySize(areaFar) > 0 {
                return areaFar[RandRange(0, ArraySize(areaFar))];
            }
            if ArraySize(areaAny) > 0 {
                return areaAny[RandRange(0, ArraySize(areaAny))];
            }
        }

        return MeetupSpotPool.PickNearbySpot(playerPos);
    }

    // Picks one of the 3 closest meetup spots in the player's current area (at least 60m away horizontally).
    public static func PickNearbySpot(playerPos: Vector4) -> MeetupSpot {
        let all = MeetupSpotPool.GetAllSpots();
        let candidates: array<MeetupSpot>;
        let distances: array<Float>;

        for s in all {
            let d = MeetupSpotPool.Dist2D(playerPos, s.pos);
            if d >= 60.0 {
                ArrayPush(candidates, s);
                ArrayPush(distances, d);
            }
        }

        if ArraySize(candidates) == 0 {
            return all[0];
        }

        // Insertion sort by distance ascending so index 0..2 are the closest spots in V's area
        let count = ArraySize(candidates);
        let i: Int32 = 1;
        while i < count {
            let keySpot = candidates[i];
            let keyDist = distances[i];
            let j: Int32 = i - 1;
            while j >= 0 && distances[j] > keyDist {
                candidates[j + 1] = candidates[j];
                distances[j + 1] = distances[j];
                j -= 1;
            }
            candidates[j + 1] = keySpot;
            distances[j + 1] = keyDist;
            i += 1;
        }

        let topK = Min(count, 3);
        let pick = RandRange(0, topK);
        return candidates[pick];
    }
}

public struct MeetupOffer {
    public let id: Int32;
    public let npcName: String;
    public let clientTier: String;
    public let message: String;
    public let minRankTier: Int32;
    public let minBedCred: Int32;
    public let vipBonusEddies: Int32;
    public let bonusSubs: Int32;
    public let subd: Int32;
    public let clientID: Int32;
}

public class ContactPool {
    public static func GenerateOffers() -> array<MeetupOffer> {
        let pool: array<MeetupOffer>;

        // Tier 1: Street / Hood Fans (Rank 1+, BedCred 0+)
        let o1: MeetupOffer;
        o1.id = 1;
        o1.npcName = "Jasmine";
        o1.clientTier = "Street Fan";
        o1.message = "Saw your new drop on Only CyberGirls. Want to meet up in person tonight? Paying extra.";
        o1.minRankTier = 1;
        o1.minBedCred = 0;
        o1.vipBonusEddies = 250;
        o1.bonusSubs = 15;
        o1.subd = 21;
        o1.clientID = 1;
        ArrayPush(pool, o1);

        let o2: MeetupOffer;
        o2.id = 2;
        o2.npcName = "Alexa";
        o2.clientTier = "Street Fan";
        o2.message = "Been subbed since your first upload. Put on your work fit and meet me — got a tip ready.";
        o2.minRankTier = 1;
        o2.minBedCred = 0;
        o2.vipBonusEddies = 300;
        o2.bonusSubs = 20;
        o2.subd = 21;
        o2.clientID = 3;
        ArrayPush(pool, o2);

        let o9: MeetupOffer;
        o9.id = 9;
        o9.npcName = "Tina";
        o9.clientTier = "Street Fan";
        o9.message = "Your latest shot is fire, choom. Let's meet up nearby — I've got extra eddies for you.";
        o9.minRankTier = 1;
        o9.minBedCred = 0;
        o9.vipBonusEddies = 275;
        o9.bonusSubs = 18;
        o9.subd = 21;
        o9.clientID = 2;
        ArrayPush(pool, o9);

        let o10: MeetupOffer;
        o10.id = 10;
        o10.npcName = "Whitney";
        o10.clientTier = "Street Fan";
        o10.message = "Just subbed to your feed. Wanna make it an in-person exclusive tonight?";
        o10.minRankTier = 1;
        o10.minBedCred = 0;
        o10.vipBonusEddies = 325;
        o10.bonusSubs = 22;
        o10.subd = 21;
        o10.clientID = 4;
        ArrayPush(pool, o10);

        let o11: MeetupOffer;
        o11.id = 11;
        o11.npcName = "Will";
        o11.clientTier = "Street Fan";
        o11.message = "Caught your latest drop on Only CyberGirls. Meet me on the street for a bonus tip.";
        o11.minRankTier = 1;
        o11.minBedCred = 0;
        o11.vipBonusEddies = 275;
        o11.bonusSubs = 18;
        o11.subd = 21;
        o11.clientID = 5;
        ArrayPush(pool, o11);

        let o12: MeetupOffer;
        o12.id = 12;
        o12.npcName = "Barrett";
        o12.clientTier = "Street Fan";
        o12.message = "Preem shots, V. Put on your work outfit and meet me nearby — eddies ready.";
        o12.minRankTier = 1;
        o12.minBedCred = 0;
        o12.vipBonusEddies = 300;
        o12.bonusSubs = 20;
        o12.subd = 21;
        o12.clientID = 6;
        ArrayPush(pool, o12);

        // Tier 2: Rich Night City Fans (Rank 2+, BedCred 0+)
        let o3: MeetupOffer;
        o3.id = 3;
        o3.npcName = "Kimiko";
        o3.clientTier = "Rich Fan";
        o3.message = "Your feed is all over Jig-Jig Street. Book a private meet with me and I'll add a fat bonus.";
        o3.minRankTier = 3;
        o3.minBedCred = 0;
        o3.vipBonusEddies = 550;
        o3.bonusSubs = 30;
        o3.subd = 1;
        o3.clientID = 1;
        ArrayPush(pool, o3);

        let o4: MeetupOffer;
        o4.id = 4;
        o4.npcName = "Dante";
        o4.clientTier = "Rich Fan";
        o4.message = "Best chrome on the Net. Name your spot once you're dressed — eddies are waiting.";
        o4.minRankTier = 3;
        o4.minBedCred = 1;
        o4.vipBonusEddies = 650;
        o4.bonusSubs = 35;
        o4.subd = 1;
        o4.clientID = 6;
        ArrayPush(pool, o4);

        // Tier 3: Corpo VIPs (Rank 3+, BedCred 1+)
        let o5: MeetupOffer;
        o5.id = 5;
        o5.npcName = "Brenda";
        o5.clientTier = "Corpo VIP";
        o5.message = "Need to unwind after a brutal board meeting. I only book Kabuki Stars or higher.";
        o5.minRankTier = 4;
        o5.minBedCred = 1;
        o5.vipBonusEddies = 1100;
        o5.bonusSubs = 50;
        o5.subd = 11;
        o5.clientID = 1;
        ArrayPush(pool, o5);

        let o6: MeetupOffer;
        o6.id = 6;
        o6.npcName = "Jackson";
        o6.clientTier = "Corpo VIP";
        o6.message = "Your Verified feed is worth every eddie. Accept my booking and I'll spread the word.";
        o6.minRankTier = 5;
        o6.minBedCred = 2;
        o6.vipBonusEddies = 1350;
        o6.bonusSubs = 60;
        o6.subd = 11;
        o6.clientID = 5;
        ArrayPush(pool, o6);

        // Tier 4: Arasaka Elite Whales (Rank 4+, BedCred 2+)
        let o7: MeetupOffer;
        o7.id = 7;
        o7.npcName = "Freya";
        o7.clientTier = "Arasaka Whale";
        o7.message = "Watson Verified legends don't come cheap, and I don't care. Meet me for an elite payout.";
        o7.minRankTier = 6;
        o7.minBedCred = 2;
        o7.vipBonusEddies = 2000;
        o7.bonusSubs = 85;
        o7.subd = 14;
        o7.clientID = 1;
        ArrayPush(pool, o7);

        let o8: MeetupOffer;
        o8.id = 8;
        o8.npcName = "Haruto";
        o8.clientTier = "Arasaka Whale";
        o8.message = "Top of Night City's charts. Accept my private request for a corporate-grade bonus.";
        o8.minRankTier = 7;
        o8.minBedCred = 3;
        o8.vipBonusEddies = 3000;
        o8.bonusSubs = 120;
        o8.subd = 14;
        o8.clientID = 5;
        ArrayPush(pool, o8);

        // Tier 5: Night City Celebrities (Rank 5+, BedCred 3+) — Named NA VIPs
        let o13: MeetupOffer;
        o13.id = 13;
        o13.npcName = "Blue Moon";
        o13.clientTier = "NC Celebrity";
        o13.message = "Omg V, your Only CyberGirls feed is SO nova! Keep it low-key and meet me tonight — paying VIP rates!";
        o13.minRankTier = 7;
        o13.minBedCred = 3;
        o13.vipBonusEddies = 3500;
        o13.bonusSubs = 150;
        o13.subd = 264;
        o13.clientID = 1;
        ArrayPush(pool, o13);

        let o14: MeetupOffer;
        o14.id = 14;
        o14.npcName = "Aurore";
        o14.clientTier = "NC Celebrity";
        o14.message = "Cheri, your latest set caught my eye. Meet me in private — I never skimp on quality.";
        o14.minRankTier = 7;
        o14.minBedCred = 3;
        o14.vipBonusEddies = 3800;
        o14.bonusSubs = 160;
        o14.subd = 263;
        o14.clientID = 1;
        ArrayPush(pool, o14);

        let o15: MeetupOffer;
        o15.id = 15;
        o15.npcName = "Jefferson";
        o15.clientTier = "NC Celebrity";
        o15.message = "Discretion is paramount, V. Your profile is the talk of Charter Hill — name your spot.";
        o15.minRankTier = 8;
        o15.minBedCred = 3;
        o15.vipBonusEddies = 3500;
        o15.bonusSubs = 150;
        o15.subd = 134;
        o15.clientID = 1;
        ArrayPush(pool, o15);

        let o16: MeetupOffer;
        o16.id = 16;
        o16.npcName = "Mr. Hands";
        o16.clientTier = "NC Celebrity";
        o16.message = "A top creator deserves top-tier patronage. Accept my private arrangement — generous eddies guaranteed.";
        o16.minRankTier = 8;
        o16.minBedCred = 3;
        o16.vipBonusEddies = 3800;
        o16.bonusSubs = 160;
        o16.subd = 142;
        o16.clientID = 1;
        ArrayPush(pool, o16);

        // Tier 6: Night City Icons (Rank 6, BedCred 4+) — Ultra-Exclusive Named VIPs
        let o17: MeetupOffer;
        o17.id = 17;
        o17.npcName = "Lizzy Wizzy";
        o17.clientTier = "NC Icon";
        o17.message = "Chrome recognizes chrome, darling. #1 on the Net deserves a legendary private night — eddies are no object.";
        o17.minRankTier = 8;
        o17.minBedCred = 4;
        o17.vipBonusEddies = 5000;
        o17.bonusSubs = 220;
        o17.subd = 274;
        o17.clientID = 1;
        ArrayPush(pool, o17);

        let o18: MeetupOffer;
        o18.id = 18;
        o18.npcName = "Elizabeth Peralez";
        o18.clientTier = "NC Icon";
        o18.message = "Strictly off the record, V. Your Top 0.1% feed is breathtaking — meet me for an executive payout.";
        o18.minRankTier = 9;
        o18.minBedCred = 4;
        o18.vipBonusEddies = 4500;
        o18.bonusSubs = 200;
        o18.subd = 272;
        o18.clientID = 1;
        ArrayPush(pool, o18);

        let o19: MeetupOffer;
        o19.id = 19;
        o19.npcName = "Goro";
        o19.clientTier = "NC Icon";
        o19.message = "V... I did not expect to find you at the top of this Net site. Meet me discreetly. I will pay honorably.";
        o19.minRankTier = 9;
        o19.minBedCred = 4;
        o19.vipBonusEddies = 4500;
        o19.bonusSubs = 200;
        o19.subd = 141;
        o19.clientID = 1;
        ArrayPush(pool, o19);

        let o20: MeetupOffer;
        o20.id = 20;
        o20.npcName = "Aymeric";
        o20.clientTier = "NC Icon";
        o20.message = "Only the #1 creator in Night City will do. Accept my private booking for an unforgettable bonus.";
        o20.minRankTier = 9;
        o20.minBedCred = 4;
        o20.vipBonusEddies = 5000;
        o20.bonusSubs = 220;
        o20.subd = 131;
        o20.clientID = 1;
        ArrayPush(pool, o20);

        return pool;
    }

    public static func GetOfferById(id: Int32, out found: MeetupOffer) -> Bool {
        let all = ContactPool.GenerateOffers();
        for o in all {
            if o.id == id {
                found = o;
                return true;
            }
        }
        return false;
    }

    // Picks a new contact not already in existingIds that V currently qualifies for (rank & BedCred).
    public static func PickNewOffer(
        rankTier: Int32,
        bedCred: Int32,
        existingIds: array<Int32>,
        out picked: MeetupOffer
    ) -> Bool {
        let all = ContactPool.GenerateOffers();
        let eligible: array<MeetupOffer>;

        for o in all {
            if !ArrayContains(existingIds, o.id) && o.minRankTier <= rankTier && o.minBedCred <= bedCred {
                ArrayPush(eligible, o);
            }
        }

        if ArraySize(eligible) > 0 {
            picked = eligible[RandRange(0, ArraySize(eligible))];
            return true;
        }

        return false;
    }
}
