# Learning Hub — two-minute feature film

A Remotion project that renders a 2:00 product film about **Learning Hub** and **Diginsight SmartDocs**
deterministically to MP4.

The film is *compiled*, not generated: real product captures underneath, code-drawn overlays on top.
Everything valuable in this story is text and UI — the two things video models render worst — so no frame
is model-generated.

## Install and run

```bash
npm install
npm run preview     # Remotion Studio
npm run render      # -> out/learning-hub-features.v1.mp4
npm run typecheck
```

Render a single frame while iterating:

```bash
npx remotion still src/index.ts learning-hub-features out/probe.png --frame=2220
```

## Where to change what

Timings live in **one** file. A timing fix is a one-line edit in `src/script.ts`.

| Act | Time | Beats | Overlays | File |
|---|---|---|---|---|
| 0 — the proof frame | 0:00–0:10 | `a0-fade`, `a0-hook` | `CounterRoll` | `src/overlays/Act1Overlays.tsx` |
| 1 — gather | 0:10–0:34 | `a1-catalog`, `a1-stars`, `a1-pipeline`, `a1-session` | `CatalogPopulate`, `CatalogStars`, `PipelineReveal`, `SidebarFill` | `src/overlays/Act1Overlays.tsx` |
| 2 — keep | 0:34–1:00 | `a2-notify`, `a2-bold`, `a2-source`, `a2-refs` | `NotificationFill`, `NewArticleBold`, `InlineSourceAnchor`, `ReferenceCascade` | `src/overlays/Act2Overlays.tsx` |
| 3 — enrich | 1:00–1:16 | `a3-read`, `a3-terms`, `a3-gap` | `TocReveal`, `TermSweep` | `src/overlays/Act2Overlays.tsx` |
| 4 — stay true | 1:16–1:44 | `a4-time`, `a4-stale`, `a4-score`, `a4-green`, `a4-red` | `ValidationChip`, `RiskStages`, `RiskGreen`, `RiskRedFreeze` | `src/overlays/Act4Overlays.tsx` |
| 5 — the platform | 1:44–1:55 | `a5-live`, `a5-engine` | `BandsBuild`, `SmartDocsMark` | `src/overlays/Act4Overlays.tsx` |
| 6 — close | 1:55–2:00 | `a6-close` | end card | `src/Video.tsx` |

| Concern | File |
|---|---|
| Timings, voiceover, on-screen text | `src/script.ts` |
| Colours, type, frame size | `src/theme.ts` |
| Where each overlay lands on its capture | `src/anchors.ts` |
| Panel geometry, focus framing, caption band | `src/components/Panel.tsx` |
| Shared overlay primitives | `src/overlays/kit.tsx` |

`captions.srt` is generated from the `vo` column of `src/script.ts`. Regenerate it if the script changes.

## Rules the code enforces

1. **Captures are the only source of truth.** No invented screens, no restyling, no re-tinting the product
   blue (`#266FE6`, sampled — never approximated).
2. **One CONCEPT pill, and only one.** `ValidationChip` is the only overlay that introduces UI the product
   does not have. It is rendered at frame level in `Video.tsx`, not inside the capture's overlay layer,
   because a focus-framed beat clips that layer and would push the pill out of shot.
3. **"The loop runs."** Never a claim of continuous monitoring or scheduled alerting.
4. **On-screen words come only from the `text` field** of a beat.
5. **Contrast is structural.** Captions render on the navy band below the panel, never over a light capture:
   teal on navy ≈ 9.4:1, amber on navy ≈ 7.8:1.
6. **One overlay in motion at a time**; captures scale at most 1.08× across a beat.
7. **Autonomy is the default.** In `RiskRedFreeze` the green lane has already fired before the red lane
   lights. Rendering red first, or alone, inverts the product's design.

## Two decisions worth knowing

**Focus framing.** Contain-fitting a full page into the panel renders product text at roughly six pixels —
illegible. Beats whose payload is small UI (`a1-stars`, `a3-gap`, `a4-stale`) declare a `focus` rect and are
framed on that region. It is a static framing choice applied before the beat starts, not a move, so the
≤1.08× scale rule still holds.

**No scrim over the captures.** The brief asked for a 30% navy scrim behind any capture carrying text.
Because captions sit on the navy band rather than over the capture, the scrim bought no contrast — and it
visibly re-tinted the product, which rule 1 forbids. Contrast is met structurally instead. If you reinstate
the scrim, note that overlay patches draw *above* it and will stand out as bright rectangles.

## Determinism

Every animation is a pure function of the frame number: no `Math.random`, no `Date`, no network calls, no
runtime asset generation. Two renders of the same commit produce identical frames.

## The live demo film (`demo/`)

A second film, recorded from the **real product** rather than from captures: SmartDocs running on
`feature/newstyle` under the `devlearn` profile, driven through a scripted tour by Playwright and
narrated in an Apple-keynote cadence.

```bash
# 1. SmartDocs must be running in a visible console (repo rule), devlearn profile:
#    cd ../../../Diginsight/smartdocs.01/src/Diginsight.SmartDocs.Web
#    dotnet run --launch-profile "https - devlearn"

cd demo
python tts.py            # narration -> demo/audio/*.wav
python tour.py warm      # warm SmartDocs' on-demand renderer
python tour.py record    # drive + record -> demo/video/*.webm
python compose.py        # -> out/learning-hub-demo.v1.mp4 + .srt
```

| File | Role |
|---|---|
| `demo/narration.json` | The script: beat slots, SSML with deliberate breaks, captions |
| `demo/tts.py` | Azure AI Speech synthesis, one WAV per beat |
| `demo/tour.py` | Playwright choreography, wall-clock aligned to the beat slots |
| `demo/compose.py` | Trims the recording and mixes the narration at absolute offsets |

### Speech auth — Entra ID only

The Foundry account has `disableLocalAuth: true`, so API keys do not exist for it. The Speech REST
endpoint is called with the composite header `Bearer aad#{resourceId}#{aadToken}`. **No secret is
ever written to disk**; the caller exports a short-lived token:

```powershell
$env:SPEECH_RESOURCE_ID = '<ARM id of the AIServices account>'
$env:SPEECH_REGION      = 'italynorth'
$env:SPEECH_TOKEN       = az account get-access-token --resource https://cognitiveservices.azure.com --query accessToken -o tsv
```

No new Azure resource was created — the existing AIServices account already covers Speech.

### Five traps this code encodes

**The theme lives on the header, not the body.** `document.body` stays white in every theme, so a
luminance probe on it always reads "light" and flips the theme the wrong way. `tour.py` sets
`localStorage['lh-theme']` directly and asserts on the *header* colour.

**The page does not scroll — `main.content` does.** SmartDocs renders the article inside an inner
scroll container, so `document.scrollingElement.scrollTop = y` is a silent no-op: the tour appears
to run correctly while nothing moves. `glide()` resolves the real scroll container before scrolling.

**The notifications panel traps every click.** Opening it installs a `.notify-backdrop` that
intercepts all pointer events and does **not** respond to Escape. A missed dismissal is silent and
catastrophic — each later beat burns its whole slot on click timeouts. `dismiss_overlay()` clicks
the close button or the backdrop and verifies the backdrop is gone.

**`a.brand` is literally "Learning Hub".** An unscoped text match for an article called "Learning
Hub …" silently clicks the header and navigates home. Sidebar clicks are scoped to `.sidebar a`.

**`-ss` must be an input option.** As an output option it seeks the assembled narration too,
sliding the whole voice track earlier by the trim amount — the video looks right and the words
land in the wrong place. `compose.py` puts the seek before `-i` on the video input only, and the
composition is verified by measuring per-beat audio RMS at each slot start.

## Assets (Remotion film)

`public/` holds thirteen captures. Three are cropped derivatives — `001.01-learn-site-cropped.png`,
`001.02-conference-scraping-cropped.png` and `03. diginsight smartdocs-cropped.png` — with browser chrome,
personal bookmarks, an OS taskbar, and non-production host names removed. **Never swap in the uncropped
originals.** The SmartDocs capture is additionally cropped to its main column because the repository's About
sidebar exposed a host name inside the page.
