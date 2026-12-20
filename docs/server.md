# Server

`Somtum.Plara.Server` is a small HTTP service around the library. Your website sends it each ranked play, and it
answers with the play's stars and pp.

It runs the custom rulesets' own (third-party) code, so **run it as a process of its own**. Then a ruleset that hangs
or crashes takes it down, not your game server. Every map is rated with a 30-second limit.

## Running

```sh
dotnet run --project src/Somtum.Plara.Server
# or
docker build -t plara . && docker run -p 9100:9100 -v plara-data:/app/data plara
```

| Variable | Default (Docker) | What |
|---|---|---|
| `PORT` | `9100` | Where it listens. |
| `PLARA_RULESET_DIR` | `/app/data/rulesets` | Downloaded ruleset DLLs, named by SHA-256. |
| `OSU_CACHE_DIR` | `/app/data/osu` | `.osu` files, by beatmap id. Missing ones are fetched from `osu.ppy.sh/osu/{id}` and kept. **A private server should share its own `.osu` cache here**: custom maps' `.osu` files are only there. |

It has no authentication. Keep it on a private network, reachable only by your website.

## API

JSON in and out, in snake_case. Every answer carries `version`: the Pla-ra version (`PlaraProfiles.VERSION`) the
numbers come from.

Every rating request names the ruleset **release** the play was made on:

| Field | What |
|---|---|
| `assembly` | The ruleset's assembly name, e.g. `osu.Game.Rulesets.Sentakki`. |
| `download_url` | An `https` address of the DLL. |
| `sha256` | The DLL's SHA-256 (hex). The download must match it. |

### `POST /pp`

A play's pp and stars.

```json
{
  "assembly": "osu.Game.Rulesets.Hishigata",
  "download_url": "https://github.com/LumpBloom7/hishigata/releases/download/2026.920.0/osu.Game.Rulesets.Hishigata.dll",
  "sha256": "7cb63b12600fd4ce5bc0a3f1cef2873e5e4e12fcea69c3a4057ae7d7b89dc0be",
  "beatmap_id": 4750576,
  "mods": [{ "acronym": "HD" }],
  "statistics": { "great": 150, "ok": 16, "miss": 28 },
  "maximum_statistics": { "great": 194 },
  "accuracy": 0.85567,
  "passed": true,
  "checksum": "3b2c1f6a0d0f4f6e9b8a7c6d5e4f3a2b"
}
```

- `mods`: lazer's JSON (`[{acronym, settings?}]`), as the client submitted them.
- `statistics` and `maximum_statistics`: by lazer's `HitResult` names (`great`, `ok`, `miss`, `large_tick_hit`, …), as
  osu-web stores a score's.
- `accuracy`: the ruleset's own accuracy for the play. pp uses it, but never more than the ruleset's score processor makes
  of `statistics` and `maximum_statistics` (so a made-up accuracy can't add pp).
- `checksum` (optional, also on `/stars` and `/pp-calc`): the .osu MD5 the play was on (lazer's `beatmap_hash`). A kept
  .osu that isn't it is fetched again from osu.ppy.sh; one that still isn't it gets `retry: true`.

```json
{ "pp": 34.287, "stars": 4.8191, "version": 1, "reason": null, "retry": false }
```

`pp` is `null` when the play gives none, and `reason` says why:

| `reason` | `retry` |
|---|---|
| The play didn't pass. | false |
| A mod of the play gives no pp. / This ruleset gives no pp. | false |
| The play's judgements (… of …) don't fit the map (… notes). | false |
| Pla-ra has no profile for … | false |
| The downloaded ruleset isn't the pinned one (its SHA-256 differs). | false |
| The ruleset couldn't rate beatmap …: … | false |
| Couldn't download the ruleset / get beatmap …'s .osu: … | **true** |
| Beatmap …'s .osu isn't the version the play was on (MD5 …). | **true** |
| Rating beatmap … took longer than 30 s. | **true** |
| … was pinned again: the sidecar is restarting to load it. | **true** |

With `retry: true`, ask again later. Otherwise the answer is final for that version.

**The judgements check.** The basic judgements in `maximum_statistics` must equal the converted map's judged notes
(with the play's mods). A pass judged every note, so the judged ones in `statistics` must be exactly that many (before
Pla-ra 2 fewer were let through, so leaving the misses out dodged their cost). A scripted submit with made-up statistics
gets no pp.

### `POST /stars`

A map's stars in a ruleset, with mods. The same ruleset fields, plus `beatmap_id` and `mods`.

```json
{ "stars": 4.8191, "version": 1, "reason": null }
```

### `GET /version`

What it runs: Pla-ra's version, osu!'s, and every profile.

```json
{
  "version": 1,
  "osu_game": "2026.1026.0.0",
  "profiles": [
    { "assembly": "osu.Game.Rulesets.Bosu", "source": "plara", "scale": 0.071, "gives_pp": true },
    ...
  ]
}
```

### `GET /health`

`ok`.

## How rulesets are loaded

- **Pinned releases.** A DLL is downloaded once, checked against `sha256` (50 MB at most), and kept by its hash. A
  pinned release never changes, so ratings are cached for a day by release, map and mods.
- **The default load context.** osu! finds a ruleset's types with `Type.GetType`. A ruleset loaded into an
  `AssemblyLoadContext` of its own fails with "Ruleset could not be loaded (Type lookup failure)". So DLLs go into the
  default context.
- **One release per assembly.** The default context can hold only one release of an assembly. When a request names a
  new release of a ruleset that's already loaded, the server **stops itself** and answers `retry: true`. Run it under
  something that restarts it (Docker's `restart: unless-stopped`, systemd); it loads the new release on the next
  request.
- **osu!'s version.** Rulesets are built against some release of `ppy.osu.Game`, and the server runs the one in its
  project file. A ruleset built against a much older or newer osu! may fail to load or to rate maps. The answer then
  says so.
