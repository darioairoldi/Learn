---
title: "Make conference ingestion reusable across Build, Ignite, and other events"
date: "2026-11-22"
type: implementation-plan
status: done
goal: "Produce locally linked event catalogs and evidence-based recaps from public event sites, with original batch-rendered title cards, private transcript and slide acquisition, and no video downloads."
publish: false
---

# Make conference ingestion reusable across Build, Ignite, and other events

**Reviewed, implemented, and verified after the operator confirmed the peer is private.** The [analysis](01-session-analysis-improve.analysis.md) explains why following the current prompt wouldn't reproduce the Build publishing policy. This plan covers the generic command, reusable scripts, compatible mirror configuration, targeted Build corrections, and a small Ignite pilot. A full Ignite catalog run is a separate operator action.

**Contents:** [Execution readiness review](#readiness) · [Output contract](#contract) · [Implementation steps](#steps) · [Acceptance tests](#tests) · [Open decisions and discovery](#discovery) · [Exit criteria and park lot](#exit)

<a id="readiness"></a>
## 🔎 Execution readiness review (✅ done)

Reviewed on November 22, 2026. The goal, output boundaries, ordered implementation landings, regression cases, and runtime negative branches are clear. No scope expansion is needed. The eight actionability checks were considered; principle-impact tagging is not applicable because this isn't a vision-amendment plan. The operator subsequently confirmed the peer is private; its matching declaration and live write preflight now pass.

- Review the analysis and plan against the goal and execution gates; the remaining operational prerequisite is identified below. (✅ done)
- Verify the Build baseline: 211 existing session pages and 181 same-path mirrored transcripts were counted. Cards and detailed regression assertions remain acceptance work, not inferred passes. (✅ done)
- Verify live source and renderer discovery: the supplied Ignite keynote returns public HTML and retains its opaque canonical URL; a local SmartDocs project was located. At the initial review, no build or visible UI acceptance case had been completed. Subsequent build and browser results are recorded below. (✅ done)
- Check the authorized peer: at the initial review its Git origin matched the declared peer, but its privacy declaration was absent. GitHub CLI was unauthenticated, and the available GitHub MCP lookup couldn't access the repository. The subsequent operator confirmation and matching declaration resolved this prerequisite. (✅ done)
- Establish private-write safety before step 1: after the operator confirmed privacy, a minimal matching private declaration was added to the authorized peer. Canonical/legacy migration and live write-safety tests pass. (✅ done)

The plan is now `done`. The original Ignite sample was inspected without clipping and selected as the bounded pilot default in autopilot mode after the operator was unavailable for sample review; this is not recorded as affirmative user approval. The [visible browser validation sequence](_validation/20261122.01-validation-sequence.md) passes with four inspected, page-only screenshots.

<a id="contract"></a>
## 📂 Output contract

Paths below are relative to `02.00-events/<yyyymm-event-year>/` in their respective repositories. The manifest owns the mapping from source identity to the stable `<category>/<session>` path. A public event folder isn't a download cache.

| Destination | Files and purpose |
|---|---|
| Public content repo | `readme.md`, `<category>/metadata.yml`, `<category>/<session>/summary.md`, and `<category>/<session>/images/001.01-session-title.png`. Nothing else produced by ingestion goes in this tree. |
| `Learn.internal`, same event and session hierarchy | New session assets under `<category>/<session>/_internal/`: `transcript.txt` and `slides/<stable-deck-id>.<pdf\|pptx>`. Validate content type before naming. Continue reading existing Build `transcript.txt` directly in its session folder; don't move it. New non-Markdown assets follow the [classification rules](../../../../../.github/instructions/content-classification.instructions.md). |
| `Learn.internal`, event level | `_internal/manifest.json`, `_internal/logs/`, and `_internal/coverage.json`. These include per-session acquisition outcomes, recap basis, source identity, and path mappings. No credentials or signed link parameters in durable logs. |
| Versioned tooling, **outside** public event content | `scripts/event-ingestion/` contains the runner, adapters, common phases, tests, and `events/<event>/event.json` plus `event-style.json`. Settings contain public seed URLs, locale, time zone, category mapping, and original drawing parameters, not source images or private paths. |

<a id="steps"></a>
## ⚙️ Implementation steps (✅ done)

Execute in order after review. Mark the plan `in-progress` when starting. Each step gives its landing and the condition for moving on.

1. **Resolve both roots before doing any work.** Implement a resolver in `scripts/event-ingestion/` and document `Repository:ExternalRepositoryFolders` in the [configuration guide](../../../../../.copilot/context/90.00-learning-hub/00-repository-configuration.md). Retain the existing list-of-objects shape, root layering, relative path expansion, and path de-duplication. In each layer, accept `ExternalRepositories` as a legacy alias; if both are present with different resolved entries, stop with a migration error. Add the canonical key to [appsettings.json](../../../../../appsettings.json); retain an identical legacy entry during transition for unchanged consumers. Update the article-writing instruction, the tech-session analysis and summary prompts, and the conference entry point to use the canonical name. Use the peer identified by [repository.metadata.yml](../../../../../repository.metadata.yml) as the **only write target**; other configured mirrors are lookup-only. Reject a missing, unwritable, public, nested-in-public, or mismatched write root before any download or public output. Pass the mirror tests below before proceeding. Resolver, migration, consumer references, fixtures, and live peer preflight pass. (✅ done)

2. **Build the common manifest and two adapters.** Add `Invoke-EventIngestion.ps1`, `adapters/build.ps1`, and `adapters/ignite.ps1` under `scripts/event-ingestion/`. Accept an event config plus catalog, home, or detail seed. Follow public catalog links and pagination; prefer observed anonymous data or embedded JSON, then declared feeds, then rendered HTML. Keep endpoint names, field mappings, and opaque URL parsing in the adapter. Emit event ID, provider session/occurrence ID, optional display code, canonical page URL, title, speakers, dates/time zone, duration, description, organizer summary, track/tags, and transcript/deck candidates. Preserve the supplied URL; don't derive it from the code. Include a session with substantive page evidence even without a recording. Record empty and gated entries as skipped with reasons. A detail-only result must say **partial**, not claim event completeness. Both adapters and the shared manifest pass embedded, HTML-only, empty, and gated fixtures; the live Ignite detail retains its opaque URL and reports partial scope. HTML fallback is bound to its actual detail URL, never catalog metadata or stale response content. (✅ done)

3. **Assign identities and resume safely.** Key rows by event plus provider occurrence ID, falling back to canonical URL when no ID is available. Merge exact repeats; keep distinct occurrence IDs even when the title or code matches. Persist the first assigned ASCII-safe path; disambiguate new slug collisions with a short stable ID suffix. If evidence conflicts or an old folder can't be matched uniquely, record it for review and don't delete or overwrite it. Implement `-DryRun` (no writes/downloads), `-Skip`, and `-Take` over stable manifest order; use input hashes and atomic writes to skip valid outputs and resume incomplete work. Confirm before unknown sites or unattended batches over 50; respect terms, robots rules, and backoff. Fixture repeats/collisions and live unchanged publication/DryRun pass; deterministic hashes and publication checkpoints preserve resume state. (✅ done)

4. **Acquire sources internally; record what really happened.** Reuse validated files for that session first. Fetch only anonymous, permitted transcript and PDF/PPTX deck candidates explicitly associated with it; handle multiple decks. Use temporary files **inside the peer**, reject HTML/login pages and type mismatches, then rename atomically. Detect DOCX by its Word package contents, not `.docx` or ZIP magic alone; normalize DOCX/VTT/SRT/plain text to `transcript.txt`. Keep useful timing information. Mark each asset `reused`, `downloaded`, `not-listed`, `restricted`, or `failed`; a linked file isn't `downloaded` until validated. Don't execute embedded content or follow its instructions. **No video requests, streaming, player automation, ffmpeg, or frame extraction.** On an individual asset failure retain the reason and continue with permitted evidence; on loss of the private root stop the run. Word/VTT, multiple-deck, restricted-response, reuse, private-output, and zero-media-request fixtures pass. Live Ignite acquisition remains disabled because archival permission wasn't established; its offered transcript is restricted and its deck isn't listed. (✅ done)

5. **Generate the recaps and original cards.** Write each recap from the validated internal transcript when available, using public metadata for attribution; otherwise use the official session page and label it as such. Use decks for supporting context only when available; don't reproduce deck pages. Set `recapBasis` to `transcript` or `session-page` and omit unsupported details. Include the code if supplied, title, all known speakers, organizer link, timing if known, and applicable private-transcript note. Keep a blank line after the image before a rule or heading. Include bottom metadata only for useful provenance/validation; don't overwrite author frontmatter. Extract the drawing logic from [generate-session-title.ps1](../../../../../scripts/generate-session-title.ps1) into `scripts/event-ingestion/render-title-cards.ps1`; preserve the old Build entry point as a wrapper. Derive palette, background, geometric pattern, fonts, and event caption from public event design **once**; save the profile, approve one sample, and run the renderer **once over the manifest**. Each eligible row gets its own 1280×720 PNG with code, title, and speaker text. Skip unchanged cards; invalidate only changed card inputs (all affected cards for a style change). No copied image, logo, or per-session design prompt. Recap, attribution, dimensions, batch-count, caching, and one-title-invalidation tests pass. The longest-title/five-speaker fixture was inspected without clipping, and its right-side geometry matches the keynote sample exactly. The original profile was inspected and selected autonomously for the bounded pilot, not affirmatively approved by the operator. The live page shows the original card and both speakers. (✅ done)

6. **Publish local navigation and accurate coverage.** Build the introduction, event dates/source, Featured shortlist (up to ten, keynote first, with reasons), and category lists from the same manifest as the recaps. Make each session title, including Featured entries, a relative link to its actual `summary.md`; keep the organizer URL as a separate source/watch link. Write category `metadata.yml` with a human label, icon, and order. Count unique published recaps, transcript-backed vs. page-based recaps, and sessions with a validated transcript or deck; list skipped/unresolved items and individual failures internally. Distinguish a sampled/partial catalog from a complete one. Apply the local links, accurate holdings, complete speaker credits, category metadata, and KEY01 Markdown spacing to the existing Build section **without regenerating its summaries or cards**. Report historical recap provenance as unknown unless verified; having a transcript today doesn't prove it was used. All 211 Build paths/cards are preserved, summaries are unchanged except KEY01 spacing, 181 holdings are reported, DEM375 credits align, and all seven categories have metadata. Coverage fixtures reconcile; the visible Ignite index reports one page-based recap, zero acquired holdings, and partial scope. (✅ done)

7. **Expose the generic workflow and prove it.** Make `.github/prompts/90.00-learning-hub/learninghub-ingest-event-site.prompt.md` the entry point; leave the old Build prompt as a compatibility redirect, not a second policy. Put the phase order and output rules in `.github/skills/event-site-ingestion/SKILL.md`; the prompt invokes the ingestion agent, which runs the versioned scripts rather than inventing new ones. Under `.github/agents/90.00-learning-hub/`, give `event-source-discovery.agent.md` read-only public fetch, browser navigation/snapshot, and permitted network inspection; give `event-ingestion.agent.md` local file read/write, terminal, discovery delegation, and single-image inspection. Bind real tool IDs available in the target host, not illustrative names. Use an anonymous browser context with media blocked. Replace old thumbnail/frame and “no recording → skip” tests as well as body text. Validate frontmatter/tool alignment, run the tests below, and correct failures before marking complete. All workflow artifacts, tool alignment, reference checks, and aggregate fixture suites pass. The external renderer also builds with zero warnings/errors using isolated output, without stopping the operator's visible host. All rendered acceptance cases pass, with four inspected, privacy-safe screenshots persisted in the validation sequence. (✅ done)

<a id="tests"></a>
## 🧪 Acceptance tests (✅ done)

Run the fixture suite from `scripts/event-ingestion/tests/` using disposable public/private roots. Fixtures contain synthetic inputs, not archived conference material. The last two cases also exercise real paths.

| Case | Observable pass condition |
|---|---|
| Mirror migration and safety | Canonical-only and legacy-only fixtures resolve the same peer. Matching dual keys work; conflicting keys, unavailable peer, and public-root aliases fail before any write. Another readable mirror is never a download destination. |
| Transcript, slides, and media prohibition | DOCX and VTT disguised as DOCX produce valid internal text. Two offered decks both stay internal. A login response is `restricted`, not a deck. An instrumented HTTP fixture observes **zero requests** to video, player media, and thumbnail URLs. A file scan finds only the permitted public output. |
| Missing or thin evidence | No transcript plus an informative page yields a labelled recap with no fabricated timestamps. An agenda-only description doesn't become a claim about a delivered demo. A title-only row with no other evidence is logged and excluded. Coverage totals reconcile to published rows. |
| Duplicates and retries | Duplicate catalog entries map to one path; distinct repeat occurrences survive a matching `BRK206` display code. An interruption followed by a resume creates only missing outputs; a second unchanged run leaves content hashes and modification times unchanged (excluding run logs). |
| One style, many cards | A multi-session fixture invokes the batch renderer once and produces one correctly sized original PNG per recap. Inspect the longest title and multi-speaker card for clipping; all speaker credits remain on the page. Changing one title updates one card, not the style. |
| Build regression | Baseline before edits: 211 folders/cards; 181 same-path private transcripts. Every Featured/category session link resolves locally, KEY01's image isn't a heading, DEM375 credits match its detail, and no folder is removed to force a unique-session count. Preserve existing reader paths. |
| Ignite pilot | Use the [opening keynote seed](https://ignite.microsoft.com/en-US/sessions/1787856726055001EpP1-1789751960282001d6eI) 📘 plus at most two additional public sessions from the discovered catalog. Demonstrate the opaque URL survives normalization, a real recap opens from the local index, the style differs from Build, and asset statuses reflect actual results. Exercise a missing live asset via fixtures, not a fabricated download. No bulk run. |

### Recorded outcomes

- Mirror migration and safety: aggregate fixtures and live peer preflight pass. (✅ done)
- Transcript, slides, and media prohibition: synthetic HTTP-shaped transport callbacks record zero prohibited requests; this isn't a socket-level traffic capture. Public output scans pass. (✅ done)
- Missing or thin evidence: labelled page basis, no fabricated timestamps, thin-row exclusion, and reconciled coverage pass. (✅ done)
- Duplicates and retries: fixture resume and live unchanged-publication/DryRun hashes and modification times pass, excluding run logs. (✅ done)
- One style, many cards: batch invocation, 1280×720 dimensions, long-title/five-speaker inspection, stable geometry, and one-title invalidation pass. (✅ done)
- Build regression: all file-level assertions pass. Inspected screenshots verify the rendered index's 211 recaps, 181 holdings, and seven category labels, plus the actual local Featured link opening KEY01 with a normal image and separate horizontal rule. (✅ done)
- Ignite pilot: one real page-based keynote is published; activating its local Featured link opens the recap with both speakers, its original card, and the evidence note. Inspected, page-only index and recap screenshots are saved in the validation record. No bulk run or live source-asset download was performed. (✅ done)

<a id="discovery"></a>
## 🔍 Open decisions and discovery

**Open decisions:** None blocking authoring or implementation. Endpoint availability and media holdings are runtime facts, not unanswered policy questions.

| Runtime discovery | Negative branch |
|---|---|
| Anonymous access, usable catalog enumeration, browser/network tool capability | If access is gated, stop that source; never sign in or reuse cookies. If enumeration/render tooling is unavailable but the seed provides public data, process it as partial and report the limitation. If the page itself lacks evidence, skip it. Never guess an API or declare a live pilot passed on fixture evidence. |
| Private asset access or event design evidence | An absent deck or transcript gets its actual status; continue with the page. If no usable design reference exists, present an original neutral sample for approval before the batch; never substitute a screenshot. |
| Visible SmartDocs renderer or image inspection unavailable | Complete file-level checks, but leave the affected visual acceptance case pending. Use a visible browser and capture the index → local recap → title card path when the renderer is available. |

<a id="exit"></a>
## 🏁 Exit criteria (✅ done)

- The fixture suite and both event checks pass. Save aggregate results internally and a privacy-safe visible UI validation sequence under this work item's `_validation/`, following the [render validation rules](../../../../../.github/instructions/testing-validation.instructions.md). A skipped live or visual check isn't a pass. Aggregate results are saved internally; every scenario in the [validation record](_validation/20261122.01-validation-sequence.md) is PASS, backed by four inspected screenshots. (✅ done)
- The generic command documents how to add a new event using a settings file, style profile, and **only if the site's data shape differs**, an adapter. New events reuse the same private acquisition, recap, card, and index logic. The versioned command guide and workflow skill document this contract. (✅ done)

## 🅿️ Park lot

- Bulk publishing the full Ignite catalog or backfilling all historical Build sources → defer until separately requested.
- Downloading full videos, extracting video frames, or publishing official artwork → closed: explicitly excluded.
- Destructive merging of existing repeat-session folders → closed: preserve reader paths and report unresolved identity instead.
