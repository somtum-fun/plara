# Changelog

Pla-ra's version is `PlaraProfiles.VERSION`. It changes whenever stars or pp would come out differently. A server
then works out its plays again.

## 1 (2026-11-18)

- First version: stars from the rulesets' own calculators (tau, soyokaze, osu!fps, FPSosu) or Pla-ra's timing model
  (sentakki, rush!, hishigata, swing, bosu, touhosu, sandbox).
- The timing model is calibrated on 150 ranked osu! maps.
- One pp formula with a miss penalty based on the share of notes missed.
- Mod profiles: TD ×1, NF ranked with its own penalty, unreviewed mods give no pp.
- Server: `POST /pp`, `POST /stars`, `GET /version`, `GET /health`.
