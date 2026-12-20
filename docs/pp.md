# pp

One formula for every ruleset, on its stars (Pla-ra's or its own). It's in `PlaraPerformanceCalculator.Calculate`.

```
pp = 1.2 · ★³ · acc⁵ · (1 − misses/N)⁴ · length(N) · mods

length(N) = 0.95 + 0.4 · min(1, N/2000) + (N > 2000 ? 0.5 · log₁₀(N/2000) : 0)
```

| Term | What |
|---|---|
| ★ | The map's stars with the play's mods. |
| acc | The play's accuracy (0–1), as the ruleset works it out. |
| N | The map's **judged notes**: basic judgements in the converted map, nested ones too. |
| misses | The play's misses. |
| mods | The product of the play's mods' multipliers ([rulesets.md](rulesets.md)). |

Also:

- **Short maps.** Below 50 notes, pp is multiplied by N/50.
- **No Fail** is ranked. It costs `max(0.9, 1 − 0.02 · misses)` on top: 2% a miss, down to 90%.
- **Broken stars.** Stars that aren't a positive, finite number (a broken map, a ruleset bug) give 0 pp, not an error.
- **No pp** (`null`) for:
  - a mod the profile doesn't list;
  - a ruleset whose profile says it gives none (sandbox).

  The caller decides what a play without pp counts for. On somtum.fun it still counts on the map's score board.
- Only plays that **passed** get pp. That's up to the caller; the server checks it.
- The server's accuracy is the client's, but never more than the ruleset's own score processor makes of the play's
  judgements, and a pass must have judged every note ([server.md](server.md)).

## Why misses aren't osu!'s

osu!'s miss penalty is a curve on the *number* of misses. In osu! a top play usually has a handful of misses. In these
rulesets, players miss a lot more: the rulesets are new to them, and some (sentakki, touhosu) are much denser.

On somtum.fun's plays, osu!'s curve took **16 of 21 ranked passes to almost 0 pp**. Pla-ra uses the *share* of notes
missed instead, `(1 − misses/N)⁴`. Missing 10% of the notes keeps 0.9⁴ ≈ 66% of the pp, whatever the map's length.

## Dodging rulesets (bosu, touhosu)

In a bullet-dodging ruleset every bullet is a judged note and a miss is a hit taken, so N is thousands of bullets (a
3,000-object osu! map can be 27,000 touhosu notes). As a share of that, even 191 hits cost under 3%, and with No Fail
that made getting hit worth more than dodging (Pla-ra 1). Their profiles say `Dodging`, and since Pla-ra 2:

```
miss factor = 0.97^hits                 (instead of (1 − misses/N)⁴: 10 hits keep 74%, 50 keep 22%)
length      = length(min(N, 2000))      (bullets aren't length: at most ×1.35)
stars       = speed mods count as √rate (DT 1.5 ≈ ×1.22, DT 2.0 ≈ ×1.41; see stars.md)
```

Everything else (accuracy, No Fail's own cost, mods) is the same.

## Totals

```
total = Σ pp_i · 0.95^i      (each player's best pp on each map, highest first)
```

`PlaraPerformanceCalculator.Total` does this. There is **no bonus for play count**, unlike osu!'s: in a ruleset with a
few hundred ranked plays, that bonus would outweigh skill.

## A worked example

A hishigata pass of beatmap 4750576 at 4.8191★, with 194 notes, 85.567% accuracy and 28 misses:

```
1.2 · 4.8191³        = 134.30
· 0.85567⁵ (0.4587)  →  61.60
· (1 − 28/194)⁴ (0.5361) → 33.02
· length(194) (0.9888) → 32.655
· mods (none)        = 32.655 pp
```

This play is one of the tests.
