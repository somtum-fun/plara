# Rulesets

Each ruleset Pla-ra rates has a **profile** in `PlaraProfiles` (`src/Somtum.Plara/PlaraProfile.cs`), found by the
ruleset DLL's **assembly name**: the game and the server can both read it from a loaded ruleset. A profile has:

- **Source**: `Own` (the ruleset's calculator) or `Plara` (the timing model). See [stars.md](stars.md).
- **Scale**: multiplies Pla-ra's stars (1 for `Own`).
- **Mods**: the mods that give pp, with their multipliers. **Any other mod gives no pp.**
- **GivesPp**: false for a ruleset that isn't really a game (sandbox): stars only.
- **Dodging**: a bullet-dodging ruleset (bosu, touhosu): each hit taken costs 3% and bullets don't make the length bonus ([pp.md](pp.md)).

## Mod policy

| Mods | Multiplier | Why |
|---|---|---|
| DT, NC, HT, DC | ×1 | Already in the stars (the clock rate). |
| Mods that change the notes (sentakki EX, MR, CL, …) | ×1 | Already in the stars: the converted map is rated. |
| HR, SD, PF, AC and other "harder or stricter" mods | ×1 | |
| TD (touch device) | ×1 | somtum.fun's call: not nerfed. |
| NF | ×1, plus its penalty | Ranked. Costs 2% a miss, down to 90% ([pp.md](pp.md)). |
| EZ | ×0.5 | |
| Lenient mods (tau LN, LT; hishigata TW) | ×0.8 | They make the play easier without changing the notes. |
| Hidden-like (HD; tau FO, FI; osu!fps TC) | ×1.05 | |
| FL, BL | ×1.10 | |
| SO (osu!fps) | ×0.95 | |
| RX, AP | ×1 where listed | somtum.fun ranks them on boards of their own, so they aren't compared with plain plays. |
| Anything else (DA, WU, WD, AS, fun mods, a mod a new release adds) | no pp | Nobody has reviewed it yet. |

Mods whose plays somtum.fun doesn't rank at all (sentakki NT, tau DL, osu!fps MG) are the server's choice, not
Pla-ra's, and aren't listed. Pla-ra gives them no pp either.

## The profiles

The table lists the mods that give pp beyond the rate mods (DT, NC, HT, DC), which every profile has at ×1.

| Ruleset | Assembly | Stars | Scale | Mods ×1 | Other multipliers |
|---|---|---|---|---|---|
| sentakki | `osu.Game.Rulesets.Sentakki` | Pla-ra | 0.105 | NF HR SD PF C AC EX CL MR TD | HD ×1.05 |
| tau | `osu.Game.Rulesets.Tau` | own | 1 | NF HR SD PF ST IS RX AP | EZ ×0.5, LN ×0.8, LT ×0.8, FO ×1.05, FI ×1.05, FL ×1.10 |
| rush! | `osu.Game.Rulesets.Rush` | Pla-ra | 0.109 | NF SD PF | FL ×1.10 |
| hishigata | `osu.Game.Rulesets.Hishigata` | Pla-ra | 0.123 | NF HR SD IN UW | HD ×1.05, TW ×0.8 |
| soyokaze | `osu.Game.Rulesets.Soyokaze` | own | 1 | NF HR SD PF ST RD | EZ ×0.5, HD ×1.05 |
| osu!fps | `osu.Game.Rulesets.Fposu` | own (osu!'s) | 1 | NF EZ HR SD PF FL ST AC TP CL RD MR AL SG TD RX AP | HD ×1.05, TC ×1.05, BL ×1.10, SO ×0.95 |
| FPSosu | `osu.Game.Rulesets.FPSosu` | own (osu!'s) | 1 | same as osu!fps | same as osu!fps |
| swing | `osu.Game.Rulesets.Swing` | Pla-ra | 0.106 | NF SD NS AN | EZ ×0.5 |
| bosu | `osu.Game.Rulesets.Bosu` | Pla-ra | 0.071 | NF SD | EZ ×0.5, HD ×1.05; dodging ([pp.md](pp.md)) |
| touhosu | `osu.Game.Rulesets.Touhosu` | Pla-ra | 0.071 | NF SD DM NR | EZ ×0.5, HD ×1.05; dodging ([pp.md](pp.md)) |
| keybosu! | `osu.Game.Rulesets.Keybosu` | Pla-ra | 0.173 | NF HR SD PF OG MR | EZ ×0.5, HD ×1.05 |
| osu!space | `osu.Game.Rulesets.Space` | own | 1 | NF PF AC NS | none |
| sandbox | `osu.Game.Rulesets.Sandbox` | Pla-ra | 0.123 | none | gives no pp (stars only) |

For osu!fps and FPSosu, EZ, HR and FL are ×1 because osu!'s stars already count them.

osu!'s own rulesets (osu!, taiko, catch, mania) have no profile, and `PlaraCalculators` leaves them alone.

## Adding a ruleset

1. Find its assembly name (the DLL's name without `.dll`, e.g. `osu.Game.Rulesets.Sentakki`).
2. Check what its own calculator gives: real numbers, or a constant. If they're real, use `PlaraStarSource.Own` with
   scale 1.
3. With `PlaraStarSource.Plara`, calibrate its scale (see [stars.md](stars.md)).
4. Go through its mods, list the ones that give pp, and decide each one's multiplier. Leave out any mod you aren't
   sure of: it then gives no pp until someone decides.
5. Add it in `PlaraProfiles`' constructor and to the test `Every_enabled_ruleset_has_a_profile`.
6. Bump `PlaraProfiles.VERSION` ([integrating.md](integrating.md#changing-the-numbers)).

A ruleset without a profile gives no pp from the server (it answers "Pla-ra has no profile for …").
