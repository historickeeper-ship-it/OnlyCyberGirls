# Only CyberGirls — Cyberpunk 2077 Mod

Adds **Only CyberGirls** (`NETdir://onlycybergirls.net`), a fictional creator website in V's in-game computer browser. Use your real **Photo Mode** captures from `Pictures\Cyberpunk 2077` to build a gallery, attract subscribers, receive Night City comments and tips, and earn eddies.

## What the Mod Does
The mod turns V into a Night City content creator. You can choose screenshots of V, write and reroll captions, publish original posts, and track their earnings and engagement. Your creator account has persistent subscribers, post history, upload streaks, rank, rival progress, and unclaimed eddies. The site also includes a live leaderboard, creator goals, fan contacts, and optional features that integrate with **Negotiable Affection**.

## How It Works
1. **Open the site in-game.** Browser Extension adds Only CyberGirls to the Net directory and opens its custom pages.
2. **Choose a Photo Mode capture.** The mod uses Cyberpunk 2077's built-in gallery API to find screenshots in your `Pictures\Cyberpunk 2077` folder and show previews in the browser.
3. **Publish and grow.** Upload an unused capture, choose a caption, and earn subscribers and eddies. Post results, comments, and creator progress are saved with your playthrough.
4. **Build your creator rank.** Earnings and tips respond to your Street Cred and rank. Rivals progress over in-game time, while goals and milestones offer additional rewards.
5. **Connect other systems (optional).** If Negotiable Affection is installed, the mod detects it and enables rank bonuses and two-way subscriber growth; it is not required to play.

## Requirements
Install these core frameworks for **Cyberpunk 2077 2.2+ (PC)** first:
1. **RED4ext**
2. **redscript**
3. **Codeware**
4. **Browser Extension** (by r457 & gh057)

## Packing with WolvenKit (Including Custom Site Icon)
1. Open `OnlyCyberGirls.cpmodproj` in **WolvenKit**.
2. To bundle the custom **Only CyberGirls** icon & stalker avatar atlas (`source\raw\onlycybergirls\gui\icons\onlycybergirls_icons.png` and `onlycybergirls_icons_1080.png`):
   - Open **Tools → Import Tool**, select `onlycybergirls_icons.png` and `onlycybergirls_icons_1080.png`, set `TextureGroup` to `TEXG_Generic_UI`, and click **Import** (creates `source\archive\onlycybergirls\gui\icons\onlycybergirls_icons.xbm` and `onlycybergirls_icons_1080.xbm`).
   - Verify the **InkAtlas** at `source\archive\onlycybergirls\gui\icons\onlycybergirls_icons.inkatlas` points to those `.xbm` files with texture parts **`ocg_logo`** and **`ocg_stalker_avatar`**.
3. Use **Pack** / **Install** (or **Pack as Zip**). WolvenKit will bundle both `source\archive\...` (the icon `.archive`) and `source\resources\r6\...` into `packed\`.

## Manual Installation
Copy the `r6` folder from `source\resources\r6` (or `packed\r6` after packing) directly into your Cyberpunk 2077 installation directory (e.g., `Steam\steamapps\common\Cyberpunk 2077\`), so the scripts live at:
```text
Cyberpunk 2077\r6\scripts\OnlyCyberGirls\
├── OnlyCyberGirlsSite.reds
├── Data\
│   ├── AccountState.reds
│   ├── ContactData.reds
│   ├── PhotoGalleryBridge.reds
│   ├── PostData.reds
│   └── RankData.reds
├── Integrations\
│   ├── NegotiableAffectionBridge.reds
│   └── StreetLocationBridge.reds
└── UI\
    └── SitePageBuilder.reds
```

## Technical Overview
- **Site Registration (`OnlyCyberGirlsSite.reds`)**: Hooks into `BrowserGameController` via Browser Extension's `BrowserEventsListener` to add **Only CyberGirls** to the in-game Net directory and passes `GetSystemRequestsHandler()` to the page controller.
- **Native Photo Mode Gallery Bridge (`Data/PhotoGalleryBridge.reds`)**: Uses Cyberpunk 2077 2.2+'s built-in SmartFrame / Gallery screenshot API (`inkISystemRequestsHandler` + `GameScreenshotInfo`) to enumerate your real Photo Mode screenshots in `%USERPROFILE%\Pictures\Cyberpunk 2077` (sorted newest first) and stream live thumbnail previews directly into an `inkImage` widget — no C++ plugin required.
- **Persistent Progression & Facts (`Data/AccountState.reds`)**: Uses a `ScriptableSystem` with `persistent` fields so your subscribers, post history, uploaded screenshot hashes, upload streak, rank tier, defeated rivals, word-of-mouth shift subs, and unclaimed eddies save with your playthrough. First-time uploads award a **+€$150 Original Bonus** and build an **Original Upload Streak** (up to +25%), while payouts and tips scale with V's Street Cred and Creator Rank. Also syncs `QuestsSystem` facts (`ocs_rank`, `ocs_subscribers`, `ocs_leaderboard_pos`, `ocs_original_uploads`) for cross-mod integration.
- **Creator Ranks & Live Rivals (`Data/RankData.reds`)**: Defines 6 Creator Ranks (*Street Amateur* → *Top 0.1% Legend*) with payout multipliers, tip chance bonuses, milestone eddie rewards, and **12 active Night City rivals** who gain subscribers and rank up over in-game time (with HUD alerts if a rival overtakes V).
- **Optional Negotiable Affection Synergy (`Integrations/NegotiableAffectionBridge.reds`)**: Automatically detected via `@if(ModuleExists("NegotiableAffection"))` (no hard dependency). Uses NA's public API and `QuestsSystem` fact listeners (`na_trigger_payout`, `na_trigger_message`, `na_bc_count`) so climbing Only CyberGirls ranks boosts:
  - **Client Demand** (`+15%` to `+100%` faster client attraction while walking the beat)
  - **Shift Payouts** (`+10%` to `+50%` by rank, plus `+10%` when `#1` on the leaderboard)
  - **Client Satisfaction** (`+2` to `+12` Star Power bonus on good shifts via `NA_API.AdjustClientSatisfaction`)
  - **BedCred Boosts** (`+4` to `+20` BedCred points awarded on each Only CyberGirls rank-up)
  - **Two-Way Word-of-Mouth**: Good Negotiable Affection shifts grow V's Only CyberGirls subscriber count.
- **Photos & Comments (`Data/PostData.reds`)**: Formats screenshot titles, generates rerollable Night City captions, and produces rank-tiered NPC comments (including Afterlife VIPs at Rank 3+ and high-tipping Corpo Whales at Rank 4+).
- **In-Game Website UI (`UI/SitePageBuilder.reds`)**:
  - **Creator Login Page**: Pick a real Photo Mode capture of V as your Account Holder avatar, enter a fake masked password (`* * * * * * * * * * * *`), and sign in as `V`.
  - **Upload Page**: Shows **only unused Photo Mode captures** with a large `1120×630` live preview, `< Prev`, `Next >`, `Refresh`, `New Caption`, `UPLOAD PHOTO`, and **Promo Boosters** (*Jig-Jig Street Ad* `€$250` for +50% subs next upload, *Corpo Whale Feature* `€$600` for a guaranteed Corpo Whale tipper, and *Viral Push* `€$1,200` for an instant sub burst). Once a photo is uploaded, it is removed from the Upload list and moved to your published Gallery.
  - **Creator Sidebar**: Persistent right-hand panel showing your **Daily Creator Goal** (2 originals/day for +€$750 & +35 subs), **Next Rival Target & Visual Rank Progress Bar**, **Active Meetup Status**, and **Live Activity Feed**.
  - **Gallery Page**: Browse your **published Only CyberGirls portfolio** (only uploaded photos) with a `1120×630` preview, post stats, fan comments, a `SET AS AVATAR` button, and a **Portfolio Highlights** strip (total published, best earning post, most likes). Removing a tracked photo subtracts subscribers credited to its upload and creator reply; older saves have no per-photo subscriber history to backfill.
  - **Contact Me Page**: Fans (**Negotiable Affection** NPCs like *Jasmine*, *Tina*, *Whitney*, *Alexa*, *Will*, *Barrett*, *Kimiko*, *Dante*, *Brenda*, *Jackson*, *Freya*, *Haruto*) dynamically message V as your subscriber count grows (only offering contacts you already meet the Rank & BedCred requirements for). Also displays your **Top Loyal NA Clients** (live satisfaction %, shifts, and total eddies from Negotiable Affection's client memory). Accepting a request pins an unremovable, GPS-navigatable neon-pink street-level meetup spot in your exact Negotiable Affection area—arrive **on foot** wearing your Joytoy outfit to trigger the exact same NPC via `na_v_is_working = 1` (and the pin removes itself automatically once the meet finishes).
  - **Ranks Page**: Full **13-Creator Live Leaderboard** (all 12 dynamic rivals + V), visual **Rank Progress Bar**, live **Negotiable Affection Rank Synergy**, and the complete **6-Rank Roadmap** showing OCS + NA unlocks.
  - **Income Page**: Side-by-side **Only CyberGirls Income** and **Negotiable Affection Income** plus visual **Next Rank** and **BedCred Level Progress Bars**.
  - **Requests Page**: Track an active whale's spicy-photo request, view its required NSFW feed and vibe, jump to Upload to complete it, and browse saved completions with the post number and payout.

## Troubleshooting / Verification Notes
- **No Photos Shown**: Make sure you have taken at least one screenshot in Cyberpunk 2077's **Photo Mode** (saved in `%USERPROFILE%\Pictures\Cyberpunk 2077`), then click **Refresh** in the in-game browser.
- **Verify Cyberpunk 2077 2.2+ Gallery API Signatures**: All native screenshot API calls (`RequestGameScreenshotsForLoad`, `RequestGameScreenshot`, `CancelGameScreenshotRequests`, `OnScreenshotsForLoadReady`, `GameScreenshotInfo`) are isolated in `Data/PhotoGalleryBridge.reds` and match `cyberpunk\UI\fullscreen\codex\gallery\gallery.swift`.
- **Verify Browser Extension API Version**: If your installed version of **Browser Extension** uses slightly different `BrowserEventsListener` method names (check `r6/scripts/BrowserExtension/Classes/BrowserEventsListener.reds` in your game folder), update the `Init` / `GetWebPage` / `Uninit` calls in `OnlyCyberGirlsSite.reds` to match.
