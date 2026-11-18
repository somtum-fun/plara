# Integrating

Pla-ra is meant to run in two places with the **same code**:

- the game client, for what the player sees;
- the server, for what counts.

If they differ, a player sees one number in the game and another on the website.

## In a game client (an osu!lazer fork)

Copy the three files in `src/Somtum.Plara/` into the client's `osu.Game` project, for example to
`osu.Game/Rulesets/Plara/`. They use only osu.Game, and they're written in osu!'s code style. Then, wherever the game
creates a difficulty or performance calculator, ask `PlaraCalculators` instead of the ruleset:

```csharp
// was: ruleset.CreateDifficultyCalculator(beatmap)
Somtum.Plara.PlaraCalculators.CreateDifficultyCalculator(ruleset, beatmap)

// was: ruleset.CreatePerformanceCalculator()
Somtum.Plara.PlaraCalculators.CreatePerformanceCalculator(ruleset)
```

For a ruleset without a profile (osu!'s own, or one Pla-ra doesn't know), both return the ruleset's own calculators.
So the change is safe everywhere.

These are the call sites in TumThai, somtum.fun's client, as a checklist for a lazer fork of late 2026:

| File | For |
|---|---|
| `osu.Game/Beatmaps/BeatmapDifficultyCache.cs` | song select and in-game stars |
| `osu.Game/Beatmaps/BeatmapUpdater.cs` | stars stored on import |
| `osu.Game/Database/BackgroundDataStoreProcessor.cs` | stars and pp worked out in the background |
| `osu.Game/Rulesets/Difficulty/PerformanceCalculator.cs` | |
| `osu.Game/Scoring/Legacy/LegacyScoreDecoder.cs` | replays |
| `osu.Game/Screens/Play/HUD/LivePerformanceTracker.cs` | the live pp counter |
| `osu.Game/Screens/Select/BeatmapLeaderboardScore.Performance.cs` | pp on leaderboard rows |
| `osu.Game/Screens/Ranking/Statistics/PerformanceBreakdownChart.cs` | the results screen |
| `osu.Game/Screens/Ranking/Expanded/Statistics/PerformanceStatistic.cs` | the results screen |
| `osu.Game/Tests/Visual/OsuGameTestScene.cs` | tests |

A play with a mod that gives no pp gets `PlaraPerformanceAttributes.HasPp = false` with `Total = 0`. Show "-" rather
than "0pp" for it.

## In a server

1. Run `Somtum.Plara.Server` ([server.md](server.md)) beside your website.
2. When a ranked play in a custom ruleset is stored, queue a job that sends it to `POST /pp`. Use the ruleset
   **release the play was made on**: its DLL address and SHA-256. Your server should only accept plays from releases
   it pinned.
3. Store `pp` on the score: `null` when the answer has none. On `retry: true`, try again later.
4. Rank players by their best pp per map, weighted 0.95ⁱ (`PlaraPerformanceCalculator.Total`, or the same in SQL).

This is how somtum.fun does it, in its osu-web fork:

- a queued job per ranked pass (5 tries, from 30 s up to 30 min apart);
- a `recalculate` command for after an outage (`--missing`) or a new Pla-ra version (every play);
- a per-ruleset admin switch between ranking by pp and by ranked score. Pla-ra keeps working out pp either way, so a
  switch is instant.

## Changing the numbers

Any change that would make stars or pp come out differently:

1. Bump `PlaraProfiles.VERSION`, and note it in `CHANGELOG.md`.
2. Restart the server with the new build.
3. Recalculate every play's pp on the server. Answers carry `version`, so you can tell which are old.
4. Ship the same three files in the game client. Until players update, their in-game numbers are the old ones.

When a ruleset author releases a new version and you pin it, its plays are rated with that release. Recalculate that
ruleset's plays if the release changes its notes or mods, and check its mods for new ones: a new mod gives no pp until
its profile lists it.
