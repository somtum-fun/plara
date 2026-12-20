# Stars

Every ruleset's stars come from one of two places. Its profile says which (`PlaraStarSource`).

| Source | When | Rulesets |
|---|---|---|
| **Own** | The ruleset's own difficulty calculator is a real one. | tau, soyokaze. osu!fps and FPSosu use osu!'s calculator. |
| **Pla-ra** | Its own calculator is a placeholder: a constant, 0, −1 or infinity. | sentakki, rush!, hishigata, swing, bosu, touhosu, sandbox |

This is what the rulesets' own calculators gave when Pla-ra was written:

| Ruleset | Own stars |
|---|---|
| tau | real stars, and its own pp |
| soyokaze | real stars |
| osu!fps, FPSosu | osu!'s stars (they reuse osu!'s calculators) |
| sentakki | −1.25 on every map |
| rush!, hishigata | −1 |
| swing, bosu | 0 |
| sandbox | 1 |
| touhosu | ∞ |

## The timing model

`PlaraDifficultyCalculator` rates a map **after the ruleset has converted it** with the play's mods. That way it sees
exactly the notes the player plays, and a mod that adds or removes notes (sentakki's EX, a ruleset's own "no
sliders") is counted with no special case. Rate mods (DT, NC, HT, DC) are applied through the clock rate, as in osu!, except in a
`Dodging` ruleset (bosu, touhosu), where the clock rate is √rate: dodging doesn't get harder in step with the bullet
rate the way tapping does, and at the full rate DT 2.0 plays were most of the touhosu board (since Pla-ra 2).

From the converted map it uses only what every ruleset has:

- **Judged notes.** Every object, nested ones too, whose best result is a basic judgement, in time order.
- **Chords.** Notes less than 15 ms apart are one chord.
- **Holds.** Objects with a duration of 100 ms or more; it counts how many are still held when each chord comes.

Each chord after the first gets a **load**:

```
load = (1 + 0.3 · (chord size − 1)) · (1 + 0.2 · holds held) · 1000 / max(Δt, 40)
```

Here Δt is the time since the previous chord, in ms, after the rate mod. The 40 ms floor stops a 2-note "chord" just
outside the window from being worth more than a 25/s stream.

Three strain skills, built like osu!'s (`StrainDecaySkill`: 400 ms sections, peaks weighted 0.9ⁱ):

| Skill | Strain of a chord | Decay | Multiplier | What it measures |
|---|---|---|---|---|
| Density | load | 0.3 | 1 | bursts: decays fast, so only the densest moments count |
| Stamina | load | 0.85 | 0.06 | long streams: decays slowly, so it builds over a section |
| Rhythm | sin²(π · log₂(Δt / Δt_prev)) | 0.4 | 3 | rhythm changes: 0 for a gap that stays the same, doubles or halves; most for awkward ratios like 1.5× and 0.75× |

They're combined with a soft sum, then scaled:

```
D, S, R = √(each skill's difficulty value)
★ = Scale · (D^1.1 + S^1.1 + R^1.1)^(1/1.1)
```

`PlaraDifficultyAttributes` returns D, S and R as `Density`, `Stamina` and `Rhythm`, along with the judged note count
(`ObjectCount`) and the max combo.

## Calibration

The model's raw number means nothing by itself, so each ruleset has a `Scale`. Calibration (2026-11-18):

1. Take 150 random ranked osu! maps.
2. Rate each in the ruleset with Pla-ra (raw), and in osu! with osu!'s calculator.
3. `Scale` is the value that makes the **median of ★ / osu!★ equal to 1**.

| Ruleset | Scale |
|---|---|
| sentakki | 0.105 |
| rush! | 0.109 |
| hishigata | 0.123 |
| swing | 0.106 |
| bosu | 0.071 |
| touhosu | 0.071 |
| sandbox | 0.123 |

The rankings agree well: Spearman's ρ between Pla-ra ★ and osu! ★ was **0.88–0.94** across these rulesets. A map
that's hard in osu! is about as hard here, and the numbers are on a scale players already know.

## Limits

The model rates **timing only**. It doesn't see aim, reading, patterns, lanes or dodging. For a ruleset where those
matter most (bosu and touhosu are bullet-dodging games), Pla-ra's stars are the roughest. A ruleset that ships a real
calculator should use it: switch its profile to `Own`.
