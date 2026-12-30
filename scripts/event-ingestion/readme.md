---
title: "Reusable event ingestion"
description: "Operate bounded event discovery, private source acquisition, reviewed recaps, and original title-card publication."
---

# Reusable event ingestion

Use PowerShell 7.2 or newer. Discovery, acquisition, and publishing run cross-platform; the original title-card renderer uses Windows `System.Drawing`. No packages need installing. The public repository must declare an available, matching private peer; configured mirrors are lookup-only.

## ⚙️ Run an event sample

1. Copy an [event settings profile](events/ignite-2026/event.json) and [original style profile](events/ignite-2026/event-style.json) into a new event settings folder. Set public seed URLs, locale, time zone, categories, and event output path. Keep private paths and signed asset URLs out of versioned settings.
2. Review anonymous access, robots rules, and terms. Set `accessReviewed` only after that review, and `assetsPermitted` only when the associated downloads are permitted. Defaults are false; the reviewed Ignite detail profile enables page access only and documents why source acquisition remains restricted.
3. Run `Invoke-EventIngestion.ps1 -ConfigPath <settings> -Phase Discover -DryRun`. DryRun may read public pages but never downloads assets, probes write access, or changes either tree.
4. Run `-Phase Acquire -Skip 0 -Take 3`. It persists its manifest and per-session outcomes under the declared peer's event-level `_internal/`. Acquisition rediscovers candidates so signed URL parameters needn't be stored.
5. Have the [ingestion agent](../../.github/agents/90.00-learning-hub/event-ingestion.agent.md) read the validated evidence and write an internal recap JSON object keyed by manifest `identity`. Each value needs `basis` (`transcript` or `session-page`), `sourceHash` (normalized transcript hash or manifest page hash), and an original Markdown `body`. No raw transcript dumps or invented timestamps.
6. Render and inspect one sample outside public event content with [render-title-cards.ps1](render-title-cards.ps1), then approve the event style. Run `-Phase Publish -RecapsPath <internal-json> -StyleApproved -Take 3`. One renderer invocation processes the selected manifest batch.
7. Run the [tests](tests/Invoke-Tests.ps1), inspect long-title/multi-speaker cards, and validate the visible SmartDocs index → recap → card path. The [UI rules](../../.github/instructions/testing-validation.instructions.md) require a privacy-safe screenshot sequence under the work item.

## 📋 Contracts and recovery

- The [resolver](repository-roots.ps1) supports canonical `Repository:ExternalRepositoryFolders` and legacy `ExternalRepositories` at each root provider. Conflicting dual keys fail; lists compose by resolved-path union.
- Discovery is conservative: both supplied adapters report **partial** coverage. A detail URL or bounded HTML walk isn't evidence of a complete catalog.
- HTML-only fallback uses the title and description of each actual session-detail page. Catalog metadata never becomes a session, and empty or gated detail sources are reported explicitly.
- Adapters own source field mappings and observed URL shapes. Add an adapter only for a different data shape; all phases after normalization are shared. Declared anonymous catalog feeds can be supplied in `catalogSeeds`; never guess endpoints.
- Occurrence IDs are distinct from display codes. Exact repeats merge; conflicting evidence and unmatched existing pages are recorded for review, never deleted.
- `Skip`/`Take` use stable identity order. Unknown sites require `ConfirmUnknownSite`; unattended batches above 50 require `ConfirmLargeBatch`.
- Page-only recaps require substantive evidence; agenda-only information must be phrased as billed coverage. Assets are supporting evidence, not permission to reproduce source pages.
- Acquisition validates Word package contents, UTF-8 text/VTT/SRT, PDF, and PowerPoint package contents. Statuses are `reused`, `downloaded`, `not-listed`, `restricted`, or `failed`. Redirects are restricted pending review; cookies and automatic redirects are disabled.
- Atomic writes preserve unchanged content times. Cards hash their own title/speaker/style inputs and output bytes. A title change invalidates only that card; a style change invalidates affected cards. Author-edited or unmatched summaries aren't overwritten.
- Public output contains only index, category metadata, recaps, and original PNG cards. Manifests, source assets, reviewed drafts, and logs stay internal. Losing the peer stops the run.

## 🧭 Next steps

Start with a small detail-seed sample. Add observed catalog feeds or links when broader discovery is separately approved; don't turn a pilot into a bulk event publication.

## 📚 References

- [Generic command](../../.github/prompts/90.00-learning-hub/learninghub-ingest-event-site.prompt.md)
- [Workflow authority](../../.github/skills/event-site-ingestion/SKILL.md)
- [Configuration contract](../../.copilot/context/90.00-learning-hub/00-repository-configuration.md)
