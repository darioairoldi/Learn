---
title: "Two-minute Learning Hub film — issue analysis"
author: "Dario Airoldi"
date: "2026-09-09"
categories: [issue, video, learning-hub, smartdocs, playwright, azure-speech]
description: "Analysis of the production run that built two Learning Hub films, and the eleven defects it surfaced — five of which fail silently."
---

# Two-minute Learning Hub film — issue analysis

**Issue title:** Producing a two-minute Learning Hub demo film surfaced eleven defects, five of which fail silently

**Date reported:** 2026-09-09
**Reporter:** Dario Airoldi
**Status:** Resolved
**Severity:** Medium overall — **High** for the demo pipeline
**Component:** Learning Hub demo film pipeline (`src/learning-hub-film/`), with observations against Diginsight SmartDocs
**Framework:** .NET 10 (SmartDocs), Node 24 / Remotion 4.0.373, Python 3.14 / Playwright, Azure AI Speech

**Internal companion.** Real Azure identifiers, the exact material disclosed by each capture, the
three authentication shapes tried, and dated verification —
`src/docs/90. Issues/202609/20260909.01-generatevideo-features-prompt/02-analysis.internal.md` in the private peer repository.

## 📋 Table of contents

- [📝 Description](#-description)
- [🔍 Context information](#-context-information)
- [🔬 Analysis](#-analysis)
- [🔄 Reproduction](#-reproduction)
- [✅ Solution implemented](#-solution-implemented)
- [📚 Additional information](#-additional-information)
- [✔️ Resolution status](#️-resolution-status)
- [🎓 Lessons learned](#-lessons-learned)
- [📎 Appendix](#-appendix)

---

## 📝 Description

A single request — *"generate a two-minute video showing the value of Learning Hub"* — expanded into
two complete films and, along the way, exposed eleven distinct defects.

**Five of them fail silently.** They produce a video file that plays, has the right duration, and
looks superficially correct. Nothing throws. The worst of them, a no-op scroll, was present in
**every** recording made before it was found, and was only discovered because a later request forced
a check of whether scrolling actually worked.

That is the real finding of this analysis: in a media pipeline, *"it produced a file"* is not
evidence that it worked. Each stage needs an assertion that a human would otherwise have to notice
by eye.

### Impact

| Impact | Detail |
|---|---|
| Wasted production cycles | Three full record-and-compose cycles produced footage that was wrong in ways no error surfaced |
| Silent misrepresentation | A film that showed no theme change, no scrolling, and a muted product palette |
| Disclosure risk | Three captures carried a non-production host name; one leaked from **page content**, not window chrome |
| Claim risk | The first script over-claimed continuous monitoring and used a volatile article count |

---

## 🔍 Context information

### Environment

| Component | Value |
|---|---|
| Renderer | Diginsight SmartDocs, branch `feature/newstyle`, `devlearn` launch profile |
| Content | This repository, served from the filesystem, live on next request |
| Local endpoints | `http://localhost:5280`, `https://localhost:7280` |
| Static-capture film | Remotion 4.0.373, TypeScript, 3600 frames at 30 fps |
| Live-demo film | Playwright Chromium 148 (headed), page-viewport recording at 1920×1080 |
| Narration | Azure AI Speech, `en-US-AndrewMultilingualNeural`, per-beat prosody rates |
| ffmpeg | The build bundled with Remotion (`npx remotion ffmpeg`, n7.1) |

### Notable environment facts

- The Azure AI Services account used for narration has **`disableLocalAuth: true`**. API keys do not
  exist for it, so authentication is Microsoft Entra ID only.
- **No Azure resource was created.** A resource group was offered for a new Speech resource and
  deliberately not used, because the existing `AIServices` account already covers Speech.
- Remotion's bundled ffmpeg is a **reduced build**: `volumedetect` is not compiled in, so audio had
  to be verified by decoding to PCM and computing RMS directly.

---

## 🔬 Analysis

### The eleven defects

Ordered by how hard they were to detect, not by when they appeared.

| # | Defect | Detection | Severity |
|---|---|---|---|
| 1 | `glide()` scrolled `document.scrollingElement`; the article lives in an inner `main.content` container | **Silent** | High |
| 2 | The notifications panel installs a backdrop that intercepts every click and ignores `Escape` | **Silent, then cascading** | High |
| 3 | The theme probe measured `document.body`, which is white in every theme | **Silent** | High |
| 4 | `-ss` used as an output option, shifting the narration as well as the video | **Silent** | High |
| 5 | An unscoped text match hit `a.brand` (literally "Learning Hub") and navigated home | **Silent** | Medium |
| 6 | The `CONCEPT` pill was clipped out of frame on focus-framed beats | Visible on inspection | High (constraint) |
| 7 | The mandated 30 % navy scrim re-tinted the product, violating a higher constraint | Visible on inspection | Medium |
| 8 | Product text rendered ~6 px when a full page was contain-fitted | Visible on inspection | Medium |
| 9 | White-on-green chip measured 3.15 : 1 against a 4.5 : 1 requirement | Measured | Medium |
| 10 | Narration covered only 14 of 21 requested concepts | Measured | Medium |
| 11 | Key-based auth impossible (`disableLocalAuth`); first diagnosis hidden by suppressed stderr | Error surfaced, cause hidden | Low |
| 12 | The **uncropped** originals of the three disclosing captures remained beside their safe derivatives, staged for commit | **Silent** — found only by the classification pass | High |

Defect 12 deserves emphasis because it survived the fix for its own root cause. The crop gate removed
disclosure from the *films*, and it was easy to treat that as closing the issue. But the original
PNGs — address bar, personal bookmarks, taskbar, and an in-page host name — were still sitting in the
asset folder, untracked and one `git add` away from entering public history permanently. Sanitising a
derivative does not sanitise its source.

### Root causes

**Defects 1, 3 and 5 share one root cause: assuming a DOM shape instead of verifying it.**
The page was assumed to scroll, the body was assumed to carry the theme, and link text was assumed
to be unique. All three assumptions are reasonable and all three are wrong for this application.
None produced an error, because each operation *succeeded* — it simply acted on the wrong element.

**Defect 2 is an interaction-model mismatch.** A modal backdrop is a legitimate pattern, but combined
with no `Escape` handler it converts one missed dismissal into total failure of everything after it.
The cascade is what made it expensive: eight subsequent beats each burned their full slot on click
timeouts, drifting the tour ~70 seconds late before it crashed.

**Defect 4 is an ffmpeg semantics trap.** Option position changes meaning: `-ss` before `-i` seeks
that input; after all inputs it seeks the *output*, including the narration assembled by `adelay`.
The result is a perfectly valid file in which the words are early.

**Defects 6 and 7 are constraint conflicts**, not coding errors. The specification required a
`CONCEPT` pill inside the annotated panel *and* allowed focus framing that clips that panel; it
required a navy scrim over captures *and* forbade re-tinting the product. Both conflicts are only
discoverable by rendering and looking.

**Defect 10 is a memory failure.** After a long conversation with many incremental requests, relying
on recall to confirm coverage produced a script missing seven requested concepts — including three
named explicitly.

### Why "it produced a file" is not evidence

Every silent defect passed the obvious check. The pipeline emitted a 120-second, 1920×1080 MP4 with
an audio track in all cases. What distinguished a good run from a bad one was only visible in the
frames — which is exactly the thing a batch pipeline does not look at.

---

## 🔄 Reproduction

Defect 1 is the most instructive, and reproduces in a browser console on any article page:

```javascript
// Appears to work. Returns without error. Moves nothing.
document.scrollingElement.scrollTop = 1500;
console.log(document.scrollingElement.scrollTop);        // 0
console.log(document.scrollingElement.scrollHeight);     // === viewport height

// The article is inside its own scroll container
const m = document.querySelector('main.content');
console.log(m.scrollHeight, m.clientHeight);             // e.g. 104177 978
m.scrollTop = 1500;                                      // actually scrolls
```

Defect 2:

```javascript
document.querySelector("button[title='Notifications']").click();
document.querySelectorAll('.notify-backdrop').length;    // 1
// Escape does NOT dismiss it; the backdrop keeps swallowing every click
```

Defect 4:

```powershell
# WRONG - also shifts the narration built at absolute offsets
npx remotion ffmpeg -i page.webm -i beat1.wav ... -filter_complex "...adelay..." -ss 7.16 out.mp4

# RIGHT - seeks only the video input
npx remotion ffmpeg -ss 7.16 -i page.webm -i beat1.wav ... -filter_complex "...adelay..." out.mp4
```

### Affected locations

| Defect | Location |
|---|---|
| 1, 2, 3, 5 | `src/learning-hub-film/demo/tour.py` |
| 4 | `src/learning-hub-film/demo/compose.py` |
| 6, 7, 8 | `src/learning-hub-film/src/components/Panel.tsx`, `Caption.tsx`, `script.ts` |
| 9 | `src/learning-hub-film/src/overlays/Act4Overlays.tsx`, `Act2Overlays.tsx` |
| 10 | `src/learning-hub-film/demo/narration.json` |

---

## ✅ Solution implemented

### Fixes

| # | Fix |
|---|---|
| 1 | `glide()` resolves the real scroll container — `main.content`, else the first overflow-scrolling element, else the document — before scrolling |
| 2 | `dismiss_overlay()` clicks the close button or backdrop, retries up to three times, and **verifies** the backdrop is gone |
| 3 | The tour sets `localStorage['lh-theme']` directly and asserts on the **header** background colour |
| 4 | `-ss` moved before `-i` on the video input only |
| 5 | Sidebar clicks scoped to `.sidebar a`; article clicks go through the Explore card grid |
| 6 | The `CONCEPT` pill moved to frame level, pinned to the panel box rather than the clipped image layer |
| 7 | Scrim removed; captions moved to the navy band below the panel, making contrast structural |
| 8 | Per-beat static `focus` framing on a fractional rect, applied before the beat starts so the ≤ 1.08× motion rule still holds |
| 9 | Chip text changed to navy on green (5.45 : 1); row timestamps to `#5A6170` (6.22 : 1) |
| 10 | Script restructured on the five-move loop; coverage audited programmatically to 24/24 |
| 11 | Entra-only auth using the composite Authorization header; **no secret written to disk** |
| 12 | The three uncropped originals are preserved in the private peer under `_internal/` and blocked from the public repository by `asset/.gitignore`; only the cropped derivatives are committed |

### Assertions added

Each fix is paired with a check, so the failure cannot silently return:

| Check | Guards |
|---|---|
| Warm pass must print no `!` lines | 1, 2, 5 |
| Header colour asserted before and after the theme switch | 3 |
| Per-beat audio RMS non-silent at every slot start | 4 |
| Every beat's synthesised WAV must be shorter than its slot | pacing |
| Contrast computed numerically for every text/background pair | 9 |
| Coverage audited against the requested-concept list in code | 10 |

### Deliverables

| Artifact | Detail |
|---|---|
| `out/learning-hub-features.v1.mp4` | Static-capture film, 120.04 s, deterministic Remotion render |
| `out/learning-hub-demo.v1.mp4` | Live-site film, 119.3 s, narrated, 15 beats |
| `out/learning-hub-demo.v1.srt` | Captions generated from the same script data |
| `demo/narration.json` | Beat timings, per-beat prosody, SSML, captions |
| `src/learning-hub-film/README.md` | Act-to-file map and the five silent traps |

---

## 📚 Additional information

### Observations that belong to SmartDocs, not here

Three findings are properties of the renderer and should be routed to `diginsight/smartdocs` rather
than fixed in this repository:

| Observation | Why it matters beyond this film |
|---|---|
| The notifications panel does not respond to `Escape` | A dismissible modal that ignores `Escape` is an accessibility and keyboard-navigation gap, independent of automation |
| The article scrolls in an inner container, not the page | Any automation, scroll-position deep link, or "restore reading position" feature must target `main.content` |
| The brand link text duplicates an article title | Ambiguous accessible names make both automation and screen-reader navigation harder |

### Performance

Recording is real-time by construction (120 s). The dominant costs are the Remotion render
(~6 minutes for 3600 frames at concurrency 2) and the compose step. The **warm pass is not optional
overhead** — SmartDocs renders on demand, so it is what makes the recorded run represent a warm
site rather than a rendering one.

---

## ✔️ Resolution status

**Status:** Resolved — both films produced and verified.

### Verification checklist

- Both films render end to end from a clean run. (✅ done)
- Static-capture film: 120.04 s, 1920×1080; two renders of the same frame are byte-identical. (✅ done)
- Static-capture film: the two-second governance hold is byte-identical at its start and end. (✅ done)
- Live-demo film: 15/15 beats have speech at their slot start. (✅ done)
- Live-demo film: timeline contiguous to exactly 120 s with no beat overrunning its slot. (✅ done)
- Theme transition verified by header colour, dark to light. (✅ done)
- Narration coverage audited programmatically: 24/24. (✅ done)
- All text/background pairs meet 4.5 : 1, computed rather than judged. (✅ done)
- Three captures re-cropped; no chrome, address bar, taskbar or in-page host name survives. (✅ done)
- Uncropped originals preserved in the private peer and blocked from the public repository by `asset/.gitignore`; verified that `git status` no longer stages them. (✅ done)
- No Azure resource created; no secret written to disk. (✅ done)

### Follow-up actions

- Route the three renderer observations to `diginsight/smartdocs` as issues. (📌 next steps)
- Re-check the remaining captures and diagrams for in-page disclosure, not only window chrome. (📌 next steps)
- Decide whether *"the Hub notices before you do"* is defensible for a technical audience, given that staleness detection runs on invocation rather than on a schedule; *"run the loop, and it notices before you do"* is the conservative alternative. (📌 next steps)
- Add a production host to the end card, which currently omits a URL because the only host available was the non-production one. (📌 next steps)

---

## 🎓 Lessons learned

### What went wrong

**Success signals were too weak.** Every silent defect passed "a file was produced". The pipeline
needed assertions on *content* — did the scroll position change, did the header colour change, is
there audio at this timestamp — not on completion.

**Long-conversation recall is unreliable.** Seven requested concepts went missing from the script,
three of them named explicitly. Memory across a long, incremental conversation is not a coverage
mechanism; a written checklist and a scripted audit are.

**Suppressing stderr hid a root cause.** `2>$null` on the key-listing call turned a self-explaining
error into an empty result, converting a ten-second diagnosis into a multi-step investigation.

**A specification can contradict itself.** Two constraint pairs conflicted, and neither conflict was
visible until something was rendered and looked at.

### What went right

**Deriving coordinates from real pixels.** Measuring the captures — sampling the product blue,
detecting nav bands by colour, locating highlight runs — meant overlays landed on real controls
rather than on guessed positions.

**Verifying by measurement rather than by eye.** Contrast ratios, audio RMS per beat, speech
duration against slot length, and coverage against a concept list were all computed. Every one of
those checks caught something.

**Cropping rather than blurring.** Blurred chrome still reads as *"something was hidden here"*.
Cropping removes the question.

**Sanitising the derivative is not sanitising the source.** The crop gate produced safe images while
the unsafe originals sat beside them, untracked and one `git add` from permanent public history.
Only the classification pass caught it.

**Refusing to create a resource that was not needed.** Checking the existing account's `kind` before
provisioning avoided adding billable infrastructure for a capability already present.

### Improvements for the future

| Improvement | Rationale |
|---|---|
| Assert on state change, never on call success | Four of five silent defects were successful calls against the wrong element |
| Warm before recording, always | On-demand rendering makes the first pass unrepresentative |
| Audit coverage in code against a written list | Recall failed at 14/21; the audit reached 24/24 |
| Read errors before suppressing them | The suppressed error named its own cause |
| Check page **content** for disclosure, not only window chrome | The most dangerous leak was inside the rendered page |
| Remove or ignore the unsafe **source**, not just publish a safe derivative | The originals remained stageable after the crop gate "closed" |

---

## 📎 Appendix

### Related documents

| Document | Role |
|---|---|
| [01-creation-prompt.md](./01-creation-prompt.md) | The corrected, runnable procedure for reproducing the live-demo film |
| [overview.md](./overview.md) | The static-capture film's production kit and Remotion build prompt |
| [Hackathon submission description](../20260805.01-learn-deck/overview.md) | Canonical claims and the built-versus-designed ledger |
| [Wan film production kit](../20260904.04-generatevideo-prompt/overview.md) | The sibling atmospheric film |

### Timeline

| Stage | Outcome |
|---|---|
| Storytelling and prompt kit | `overview.md` — six acts, living-screenshot technique, honesty table |
| Capture crop gate | Three captures re-cropped; in-page host name found in the third |
| Remotion build | 19 source files; four defects found by probe renders |
| Live-demo pipeline | Speech, tour, compose; five silent defects found across three cycles |
| Script rewrites | Four passes; final structured on the five-move loop, coverage 24/24 |

### External references

- **[Azure AI services — authenticate with Microsoft Entra ID](https://learn.microsoft.com/azure/ai-services/authentication)** 📘 [Official]  
  Defines the composite Authorization header required when local authentication is disabled on an account.
- **[Azure AI Speech — text to speech REST API](https://learn.microsoft.com/azure/ai-services/speech-service/rest-text-to-speech)** 📘 [Official]  
  The synthesis endpoint, SSML payload and output formats used for the narration.
- **[FFmpeg documentation](https://ffmpeg.org/documentation.html)** 📘 [Official]  
  Input-versus-output option semantics — the source of the `-ss` misalignment defect.
- **[Playwright — videos](https://playwright.dev/python/docs/videos)** 📘 [Official]  
  Context-level recording that captures the page viewport without browser chrome.
- **[Remotion documentation](https://www.remotion.dev/docs/)** 📘 [Official]  
  The React video framework used for the deterministic static-capture film.
- **[WCAG 2.1 — contrast minimum](https://www.w3.org/WAI/WCAG21/Understanding/contrast-minimum.html)** 📗 [Verified Community]  
  The 4.5 : 1 threshold applied to every text and background pair in both films.
