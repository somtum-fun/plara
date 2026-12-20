# Changelog

Pla-ra's version is `PlaraProfiles.VERSION`. It changes whenever stars or pp would come out differently. A server
then works out its plays again.

## 2 (2026-12-20)

- Dodging rulesets (bosu, touhosu, profile `Dodging`): each hit taken costs 3% (0.97^hits) instead of its share of
  thousands of bullets, and the length bonus counts at most 2,000 notes. No Fail plays that got hit a lot no longer
  outrank clean ones. Their speed mods count as √rate for stars (DT 2.0 ≈ ×1.41 instead of ×2).
- sentakki: NF gives pp (with its usual cost), like every other ruleset.
- Server: a pass must have judged every note (judged == maximum), pp uses at most the accuracy the ruleset's score
  processor makes of the judgements, and an optional `checksum` (.osu MD5) makes sure the right map file is rated.
- Since 1: osu!space and keybosu! profiles; timing model counts objects without allocating (same numbers).

## 1 (2026-11-18)

- First version: stars from the rulesets' own calculators (tau, soyokaze, osu!fps, FPSosu) or Pla-ra's timing model
  (sentakki, rush!, hishigata, swing, bosu, touhosu, sandbox).
- The timing model is calibrated on 150 ranked osu! maps.
- One pp formula with a miss penalty based on the share of notes missed.
- Mod profiles: TD ×1, NF ranked with its own penalty, unreviewed mods give no pp.
- Server: `POST /pp`, `POST /stars`, `GET /version`, `GET /health`.
