---
title: "What the Build workflow needs to support other conferences"
date: "2026-11-22"
type: analysis
publish: false
---

# What the Build workflow needs to support other conferences

**Yes, the requirements are ready for a plan.** Keep Build's reader experience: an event introduction, a small Featured list, categories, and a local page for each session. Change how those pages are produced. A transcript is evidence for a recap, not a condition for publishing one. A public title card is an original illustration, not a downloaded conference asset. And an anonymously accessible download isn't necessarily something Learning Hub should redistribute.

**Contents:** [Build evidence](#build) · [Ignite evidence](#ignite) · [Publishing decisions](#decisions) · [Reuse and configuration](#reuse) · [Implementation handoff](#handoff)

<a id="build"></a>
## 🔎 What Build actually demonstrates

The [Build prompt](../../../../../.github/prompts/90.00-learning-hub/learninghub-analyze-build-conference-sessions.prompt.md) describes itself as *modeled on* the run. Its instructions and the final files are different kinds of evidence:

| Area | Observed in Build 2026 | What the prompt would do on another event |
|---|---|---|
| Event landing page | The [catalog](../../../../../02.00-events/202606-build-2026/readme.md) introduces the event, features ten sessions with reasons, and groups 211 session folders into seven categories. Its TOC targets headings in the index; watch links leave Learning Hub. | Phases 2 and 6 specify grouping, ranking, and an index, but don't enforce a working **local detail link** for every entry or create category `metadata.yml`. |
| Session detail | Each folder has `summary.md` and one PNG. The [keynote page](../../../../../02.00-events/202606-build-2026/01-general-and-keynotes/key01-microsoft-build-opening-keynote/summary.md) illustrates speaker credits, date, source, and a timestamped narrative. Its image is immediately followed by `---`, which can turn it into a heading. | Phase 5 defines a useful page structure but mandates bottom metadata. Phase 1 excludes sessions without a recording or transcript, even if the page contains enough material for a recap. |
| Title artwork | The [Build renderer](../../../../../scripts/generate-session-title.ps1) draws a 1280×720 card from code, title, and speaker names. A black background, coloured tiles, and a text caption identify the event. No slide pixels or logo are needed. | Phase 4 prefers an official thumbnail, then samples a recording with ffmpeg. Neither path reproduces the approved artwork policy. The existing renderer is a good starting point; its caption, palette, and pattern are Build-specific. |
| Private sources | The mirrored Build event tree contains **181 matching transcripts for 211 public folders**. The other 30 have no matching transcript there. Neither tree contains a deck or a video for this event. These are holdings, not proof of what Microsoft did or didn't offer. | Phase 3 can fetch and normalize captions, but doesn't direct **all** new transcripts into the internal repo. The mirror is a lookup location. Slides are mentioned as material to resolve, not as downloads to collect. |
| Identity and credit | Two BRK206 folders, one with `-r1`, expose the same code and watch link. The DEM375 index entry names two speakers; its detail page names five. | A display code alone can't distinguish a repeat occurrence from a duplicate listing. Index and detail need the same session record and speaker list. |

<a id="ignite"></a>
## 🌐 What the Ignite keynote establishes

On November 22, 2026, the [Microsoft Ignite opening keynote](https://ignite.microsoft.com/en-US/sessions/1787856726055001EpP1-1789751960282001d6eI) 📘 returned public HTML with a title, canonical page URL in `og:url`, and a description identifying Satya Nadella and Judson Althoff. The embedded session data exposed `sessionCode: KEY01`, a separate `sessionId`, a nonempty `aiDescription` and `captionFileLink`, an empty `slideDeck`, and a `downloadVideoLink`. **Only the page was read.** A caption link is a candidate, not a verified transcript; an empty deck field describes this page, not every Ignite session. The video link isn't an input to the proposed downloader.

This makes the keynote a useful pilot for two reasons. First, the URL suffix isn't `KEY01`; guessing `/sessions/KEY01` loses the supplied source. Second, the description and organizer summary provide usable evidence even if the caption can't be retrieved. A detail URL is a valid starting point. It isn't proof that the entire catalog has been enumerated.

<a id="decisions"></a>
## 📋 Decisions for future events

| Reader or operator question | Agreed behaviour |
|---|---|
| What appears on the site? | An introduction and coverage counts in `readme.md`; Featured and category entries that open local recaps; category `metadata.yml` for labels, icons, and order. A detail page credits the full known speaker list and links separately to the organizer. |
| How are the images made? | Establish the event's colours, pattern, typography, and caption **once** in `event-style.json`. One batch invocation renders one original card per session, with distinct title and speakers. No official thumbnails, logos, slide images, video frames, or full video downloads. |
| What goes into the internal repo? | Available, permitted anonymous transcripts and slide decks, including ones linked by a public page; also the manifest, acquisition logs, and coverage report. Read existing material in place. Don't stage a download in the public repo or expose a private path or asset link in a published page. |
| What if there's no transcript? | Base the recap on attributable session-page information, such as the description or organizer summary. Identify the basis, and don't invent statements or timestamps. If only the agenda is known, describe what the talk **was billed to cover**, not what was said. A bare title isn't enough for a recap. |
| How is provenance shown? | A transcript-backed recap says the full transcript is kept internally; a page-only recap says what source was used instead. The public index reports actual coverage, not “all talks have transcripts.” Bottom validation metadata is optional when it records something useful. |

<a id="reuse"></a>
## 🧰 What to reuse and what to migrate

The [June implementation proposal](<../../../80. Usecases/202606/20260605.02-conference-download/01-event-ingestion-pe-artifacts-plan.md>) documents Build's anonymous API, normalization of mislabeled caption files, and restartable batches. Keep those techniques, not its frame-extraction phase. Put discovery behind an *adapter*: the event-specific part translates organizer data into one common session record. Acquisition, recap structure, title-card rendering, index links, and validation then work on that record, regardless of site. New events shouldn't need their own copies of these scripts.

`Repository:ExternalRepositoryFolders` is the **requested canonical key**, not the current setting. The [root configuration](../../../../../appsettings.json) and [configuration guide](../../../../../.copilot/context/90.00-learning-hub/00-repository-configuration.md) use `Repository:ExternalRepositories`, with `path`/`description` objects. The [repository declaration](../../../../../repository.metadata.yml) separately identifies the authorized internal peer. Renaming only the prompt would risk a missing mirror or writes to the wrong one. The plan distinguishes *where to look* from *where ingestion may write* and preserves existing reads during migration.

<a id="handoff"></a>
## 🧭 Implementation handoff

The [execution plan](01-session-analysis-improve.plan.md) turns these decisions into script and agent changes, Build regression cases, and a bounded Ignite pilot. It does not authorize a bulk ingestion, deletion of a suspected repeat, or migration of existing private files. No out-of-scope commitment surfaced in this review; the configuration migration and the old prompt's contradictory media rules both belong to this work item.

