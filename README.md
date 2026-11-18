# Pla-ra

**Star rating and pp for custom osu!lazer rulesets.**

Custom rulesets (sentakki, tau, rush!, hishigata, soyokaze, osu!fps, swing, bosu, touhosu, …) are fun, but most of
them have no real difficulty calculator, and none has a pp system. A server that ranks them can only go by score,
which rewards playing a lot more than playing well. Pla-ra gives every ruleset a star rating and one pp formula, so
players are ranked by skill.

Pla-ra was made for [somtum.fun](https://somtum.fun), the TumThai osu! server. The same code runs in two places:

- in the **server**, which works out each ranked play's pp;
- in the **game client**, for in-game stars, the live pp counter and the results screen.

Both use the same code, so a player sees the same numbers in the game as on the website.

```
                      ┌────────────────────────┐
  game client ───────►│ Somtum.Plara (library) │◄────── Somtum.Plara.Server ◄── your website
  (in-game ★ and pp)  └────────────────────────┘        (POST /pp per play)
```

## What it does

- **Stars.** A ruleset with a real difficulty calculator keeps its own: tau and soyokaze, and osu!fps and FPSosu, which
  use osu!'s. The rest are rated by Pla-ra's **timing model**. It looks at the map *after the ruleset has converted it*
  with the play's mods, and reads what every ruleset has: when each judged note is, chords and holds. It is calibrated
  so that, over ranked osu! maps, Pla-ra ★ divided by osu! ★ has a median of 1. → [docs/stars.md](docs/stars.md)
- **pp.** One formula for every ruleset:

  ```
  pp = 1.2 · ★³ · acc⁵ · (1 − misses/N)⁴ · length(N) · mods
  ```

  The total is each player's best pp on each map, weighted 0.95ⁱ. → [docs/pp.md](docs/pp.md)
- **Mods.** Each ruleset has a *profile* listing which mods give pp and their multipliers. A mod nobody has reviewed
  gives no pp, so a new mod in a ruleset update can't be farmed. → [docs/rulesets.md](docs/rulesets.md)
- **Checks.** The server refuses pp when a play's judgements don't add up to the converted map's notes. This stops a
  scripted submit with made-up statistics. → [docs/server.md](docs/server.md)

## Repository

| Path | What |
|---|---|
| `src/Somtum.Plara/` | The library: profiles, the difficulty model, the pp formula. Depends only on `ppy.osu.Game`. |
| `src/Somtum.Plara.Server/` | An HTTP server around it. It downloads each ruleset release you pin (checked by SHA-256) and rates maps and plays. |
| `tests/Somtum.Plara.Tests/` | The formula, mods and profiles. |
| `docs/` | How it works and how to use it. |

## Quick start

You need the .NET 10 SDK.

```sh
dotnet test Plara.slnx

# the server, on :9100
dotnet run --project src/Somtum.Plara.Server
# or
docker build -t plara . && docker run -p 9100:9100 -v plara-data:/app/data plara
```

Ask it for a map's stars in a ruleset release:

```sh
curl -s localhost:9100/stars -H 'content-type: application/json' -d '{
  "assembly": "osu.Game.Rulesets.Hishigata",
  "download_url": "https://github.com/LumpBloom7/hishigata/releases/download/2026.920.0/osu.Game.Rulesets.Hishigata.dll",
  "sha256": "7cb63b12600fd4ce5bc0a3f1cef2873e5e4e12fcea69c3a4057ae7d7b89dc0be",
  "beatmap_id": 4750576,
  "mods": []
}'
# {"stars":4.8191,"version":1,"reason":null}
```

In C#, with a ruleset instance and a beatmap:

```csharp
using Somtum.Plara;

var stars = PlaraCalculators.CreateDifficultyCalculator(ruleset, workingBeatmap).Calculate(mods);
var pp = PlaraCalculators.CreatePerformanceCalculator(ruleset)?.Calculate(scoreInfo, stars);
```

`PlaraCalculators` falls back to the ruleset's own calculators for a ruleset Pla-ra has no profile for, so you can call
it for every ruleset. → [docs/integrating.md](docs/integrating.md)

## Docs

- [Stars](docs/stars.md): the timing model and its calibration.
- [pp](docs/pp.md): the formula, mods, No Fail, totals, and why misses aren't osu!'s.
- [Rulesets](docs/rulesets.md): each ruleset's profile, and how to add one.
- [Server](docs/server.md): the HTTP API, settings, and how ruleset DLLs are loaded.
- [Integrating](docs/integrating.md): in a game client, in a website, and changing the numbers safely.
- [Changelog](CHANGELOG.md)

## Status

Pla-ra is new: expect its numbers to change as it's tuned. Every change to them bumps `PlaraProfiles.VERSION`, and
every answer carries the version it's from, so servers know when to recalculate.

## License

MIT, see [LICENSE](LICENSE). Pla-ra builds on [osu!](https://github.com/ppy/osu) (MIT, ppy Pty Ltd). Custom rulesets
belong to their authors and aren't in this repository: the server downloads the releases you pin.
