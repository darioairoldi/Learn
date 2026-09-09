---
title: "Learning Hub demo film — creation prompt"
author: "Dario Airoldi"
date: "2026-09-09"
categories: [learning-hub, smartdocs, video, demo, azure-speech, playwright]
description: "The reviewed, corrected, runnable procedure that produces the two-minute narrated Learning Hub demo film from the live site."
---

# Learning Hub demo film — creation prompt

This page is the **runnable procedure** for the two-minute narrated demo film recorded from the
live Learning Hub. It is the prompt as it should be run *now* — corrected against everything the
first production run discovered, so a rerun does not rediscover the same five silent failures.

Read [02-analysis.md](./02-analysis.md) for why each correction exists. Read
[overview.md](./overview.md) for the sibling film built from static captures.

**Internal companion.** Real Azure identifiers, the commands exactly as executed including the
failures, and dated verification of every claim here — `src/docs/90. Issues/202609/20260909.01-generatevideo-features-prompt/01-creation-prompt.internal.md` in the private peer repository.

## 📋 Table of contents

- [🎯 What this produces](#-what-this-produces)
- [🧰 Prerequisites](#-prerequisites)
- [▶️ The procedure](#️-the-procedure)
- [🤖 The prompt](#-the-prompt)
- [⚠️ Five failures that are silent](#️-five-failures-that-are-silent)
- [✅ Acceptance checks](#-acceptance-checks)
- [🔁 Changing the film](#-changing-the-film)
- [📚 References](#-references)

---

## 🎯 What this produces

| Output | Detail |
|---|---|
| `src/learning-hub-film/out/learning-hub-demo.v1.mp4` | 120 s, 1920×1080, H.264 + AAC, narrated |
| `src/learning-hub-film/out/learning-hub-demo.v1.srt` | One cue per beat, generated from the same script |

The film is **recorded from the real product** — SmartDocs on `feature/newstyle` under the
`devlearn` profile — not assembled from screenshots. The page viewport is captured directly, so no
browser chrome, bookmarks bar or taskbar can appear in any frame.

---

## 🧰 Prerequisites

| Requirement | Notes |
|---|---|
| .NET SDK | Version pinned by SmartDocs' `global.json`, with `rollForward: latestFeature` |
| Node.js and npm | Supplies `npx remotion ffmpeg`, which is the only ffmpeg used |
| Python with Playwright | `python -m playwright install chromium` |
| SmartDocs clone | On branch `feature/newstyle`, as a **sibling** of this content clone |
| Azure CLI, signed in | Used only to mint a short-lived Entra token |
| Speech-capable Azure AI account | An `AIServices` account already includes Speech — **do not create a new resource without checking** |

### Speech authentication

The account used for narration has **`disableLocalAuth: true`**, so API keys do not exist for it.
This is the better position: authentication is Microsoft Entra ID only and **no secret is ever
written to disk**.

The Speech REST endpoint takes a composite Authorization header built from the literal prefix
`aad`, the account's ARM resource id and the Entra access token, joined by `#` characters. Export
three variables before synthesising:

```powershell
$env:SPEECH_REGION      = '<the account region, e.g. italynorth>'
$env:SPEECH_RESOURCE_ID = '<ARM resource id of the AI Services account>'
$env:SPEECH_TOKEN       = az account get-access-token --resource https://cognitiveservices.azure.com --query accessToken -o tsv
```

> ⚠️ **Do not use a plain bearer token, and do not use the token-exchange endpoint.** A plain bearer
> token returns **401** against the regional endpoint and **404** against the account's custom
> domain; the custom domain's `issueToken` route returns **500**. Only the composite header works.
> The 404 is the useful signal — it means the custom domain does not host the TTS route at all, not
> that the identity lacks a role.

---

## ▶️ The procedure

### Step 1 — start the renderer in a visible console (🟡 each run)

The repository requires the renderer to run in a **visible, Ctrl+C-able window** — never hidden or
backgrounded.

```powershell
$proj = "<smartdocs clone>\src\Diginsight.SmartDocs.Web"
Start-Process powershell -ArgumentList @(
  "-NoExit","-NoProfile","-Command",
  "Set-Location '$proj'; dotnet run --launch-profile 'https - devlearn'"
) -WindowStyle Normal
```

Wait for a listener on port 5280 before continuing. A cold first start can exceed 25 seconds — poll
rather than probing once.

```powershell
Invoke-WebRequest "http://localhost:5280/explore" -TimeoutSec 40 | Select-Object StatusCode
```

> The `devlearn` profile resolves content through a **relative sibling path**. If this content clone
> is not a sibling of the SmartDocs clone, or is named differently, `devlearn` serves nothing and
> the tour records an empty site.

### Step 2 — synthesise the narration (🟡 each script change)

```powershell
cd src\learning-hub-film\demo
python tts.py
```

Every beat must report `OK`. A `TIGHT` beat is acceptable; an `OVER` beat means the speech is longer
than its slot and **will be cut off** by the next beat.

### Step 3 — warm the renderer (🟡 mandatory before recording)

```powershell
python tour.py warm
```

SmartDocs renders on demand, so the first visit to any page is the slow one. The warm pass also
loads and caches the travel article's photographs. **Skipping this produces a recording of a site
that is still rendering.**

The warm pass must complete with **no `!` lines**. Any failure printed here is a selector that has
drifted, and it will silently steal an entire beat from the recording.

### Step 4 — record (🟡 each run)

```powershell
python tour.py record
```

This prints `TRIM_OFFSET=<seconds>` and writes it beside the video. The offset is the setup time
before beat 1 — the composition step trims exactly that much.

### Step 5 — compose (🟡 each run)

```powershell
python compose.py
```

Produces the MP4 and the SRT.

---

## 🤖 The prompt

Use this when asking an agent to reproduce or revise the film. It encodes the constraints that cost
a production cycle to discover.

```text
Produce a 120-second narrated demo film of Learning Hub, recorded from the live site.

## The story

Structure the film on the product's own five-move loop - Gather, Keep, Enrich, Learn in context,
Think ahead - and name those five moves in the closing beat, so the shape of the film explains
itself in retrospect.

Open with ONE line of problem, then pivot immediately to the goal. Do not dwell on loss.
The promise is: take everything you meet, from any source you decide, in any medium, and turn it
into living knowledge that is yours - with an AI that thinks WITH you, not FOR you.

## Voice

Apple-keynote cadence: short declaratives, deliberate pauses, emotional crescendo. Write the pauses
INTO the SSML as <break> elements - never as trailing silence between beats. Accelerate beat by
beat, roughly -12% to +18% prosody rate, pulling back only for the landing.

## Hard constraints

1. NO VOLATILE NUMBERS. Article and section counts change constantly. Say "thousands of files
   evolving across time", never a total. Say "hundreds of them" for conference sessions.
2. Technologies is only an EXAMPLE. The Hub goes deep in any subject - technology, art, culture,
   travel. Prove this by opening a travel article and scrolling through its photographs; colour on
   screen argues breadth better than a spoken claim.
3. Autonomy is the DEFAULT, not the exception. Say "easy changes are autonomous, relevant changes
   are developed together. All made evident. All in your control." Never imply everything waits for
   approval.
4. Never claim continuous monitoring or scheduled alerting. Staleness detection runs when the loop
   is invoked. Say "the loop runs".
5. Every beat's speech must be SHORTER than its slot. Measure the synthesised WAV; do not estimate.
6. No browser chrome, bookmarks bar, address bar or taskbar in any frame. Record the page viewport
   only.

## Coverage - all of these must appear

Any source / any medium - AI that thinks with you - feeds searched and chosen for your needs -
dashboard filters by section, author and recency - an entire conference scraped and analysed, every
track, every session, hundreds of them, "not by you, for you" - incoming information verified,
analysed, contrasted, compared, integrated and given evidence where the claim is made - what is new
arrives in bold and you are told - any subject including culture and travel WITH PHOTOGRAPHS - the
self-* run (checks itself for redundancy, watches what has gone stale, finds its own contradictions,
connects to what you know, sees its own gaps) - ideas challenged and developed with you, the
question you did not know to ask - change-risk analysis from folder and article metadata - the Hub
notices before you do - completely yours, public or private, one hub or many, showing only what
matters to you - renders live, no build - the five moves named.

Audit the finished script against this list programmatically. Do not rely on memory.

## Technical shape

- narration.json holds beat id, from/to seconds, per-beat prosody rate, SSML and caption.
- tts.py synthesises one WAV per beat and REPORTS whether each fits its slot.
- tour.py drives Playwright with wall-clock alignment: after a beat's actions it waits until that
  beat's slot ends, so page-render variance is absorbed inside the beat instead of accumulating.
- compose.py trims the recording by the measured offset and places each WAV at its absolute slot.
- Verify alignment by measuring per-beat audio RMS at each slot start. Every beat must be non-silent.
```

---

## ⚠️ Five failures that are silent

Each of these produces a file that plays. None throws. They are the reason this page exists.

| # | Failure | Why it is silent | The guard |
|---|---|---|---|
| 1 | **The page does not scroll** — the article lives in an inner `main.content` container | `document.scrollingElement.scrollTop = y` succeeds and moves nothing | `glide()` resolves the real scroll container first |
| 2 | **The notifications panel traps every click** — it installs a backdrop that intercepts pointer events and ignores `Escape` | Later beats burn their slots on click timeouts; the tour drifts minutes late | `dismiss_overlay()` clicks the close button or backdrop, then verifies |
| 3 | **The theme lives on the header, not the body** — `document.body` is white in every theme | A luminance probe on `body` always reads "light" and flips the theme the wrong way | Set `localStorage['lh-theme']` directly; assert on the **header** colour |
| 4 | **The brand link is literally "Learning Hub"** | An unscoped text match for an article named "Learning Hub …" navigates home instead | Scope sidebar clicks to `.sidebar a` |
| 5 | **`-ss` used as an output option** | It seeks the assembled narration too, sliding the whole voice track early — video looks right, words land wrong | Put `-ss` **before** `-i`, on the video input only |

---

## ✅ Acceptance checks

- Warm pass completes with no `!` lines. (🟡 each run)
- Every beat reports `OK` from `tts.py`. (🟡 each script change)
- Recording starts in a genuinely dark theme and ends in the light one; assert on the header colour, not the body. (🟡 each run)
- The travel article's photographs are on screen for the majority of their beat, not just its tail. (🟡 each run)
- Per-beat audio RMS is non-silent at every slot start. (🟡 each run)
- Output duration is 120 s ± 1 s at 1920×1080 with an audio track present. (🟡 each run)
- No frame contains browser chrome, an address bar or a taskbar. (🟡 each run)
- The narration contains no article or section totals. (🟡 each script change)

---

## 🔁 Changing the film

| To change | Edit | Then |
|---|---|---|
| Wording, pacing, beat timing | `demo/narration.json` | `tts.py` → re-time → `tour.py record` → `compose.py` |
| What is shown in a beat | the matching block in `demo/tour.py` | `tour.py warm`, then record |
| Beat set | both files — the beat ids **must** match one-to-one | verify parity before recording |

Slots are best derived from the measured WAV durations plus a small pad, rather than hand-written:
it keeps the timeline contiguous and prevents an over-long beat being clipped.

---

## 📚 References

### Internal references

- [02-analysis.md](./02-analysis.md) — the issue analysis this procedure is derived from, with root causes.
- [overview.md](./overview.md) — the sibling film built from static captures, and its Remotion build prompt.
- [Learning Hub — hackathon submission description](../20260805.01-learn-deck/overview.md) — canonical claims and the built-versus-designed ledger the narration is held to.

### Governing instructions

- `.github/instructions/testing-validation.instructions.md` — visible-browser validation and the visible-console rule for the renderer.
- `.github/instructions/content-classification.instructions.md` — the in-image disclosure rule behind the capture crops.

### External references

- **[Azure AI Speech — text to speech REST API](https://learn.microsoft.com/azure/ai-services/speech-service/rest-text-to-speech)** 📘 [Official]  
  The synthesis endpoint, output formats and SSML payload contract used by `tts.py`.
- **[Azure AI services — authenticate with Microsoft Entra ID](https://learn.microsoft.com/azure/ai-services/authentication)** 📘 [Official]  
  Defines the composite Authorization header required when local authentication is disabled.
- **[Playwright — videos](https://playwright.dev/python/docs/videos)** 📘 [Official]  
  Context-level video recording used to capture the page viewport without browser chrome.
- **[FFmpeg documentation](https://ffmpeg.org/documentation.html)** 📘 [Official]  
  Input-versus-output option ordering, `adelay` and `amix`, as used by `compose.py`.
