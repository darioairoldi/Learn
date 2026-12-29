# Learning Hub repository instructions

Identity: `darioairoldi/Learn`. Use this checkout only. Do not stage, commit or push without explicit approval.
Use [root metadata](metadata.yml) for classification when present; absent visibility requires public handling, not permission to publish.
Never infer authorization for live systems, publication, credentials or external writes.

## Repository roles

| Role | Local value |
|---|---|
| Source root | `src/` |
| Documentation root | `./` |
| Work-item root | `05.00-issues/` |
| Pipelines | `.github/workflows/` |
| Guidance registers | `.copilot/config/guidance/` |
| PE history root | `none` until an owner binds a local history |
| PE review log | `none` |
| PE effectiveness log | `none` |
| Binding root | `none` |
| Documentation configuration | `none` |
| Validation root | `none` |
| Validation catalogue | `none` |
| Published site | `none` authorized by these instructions |

## Guidance and checks

Load every matching instruction. Use the [structure contract](.copilot/context/STRUCTURE-README.md),
[capability map](.copilot/context/00.00-core/10.10-capability-map.md) and
[artifact index](.copilot/context/09.00-artifact-engineering/00.10-context-structure-index.md)
for current commands. Use `authoring-config.yml` for local exclusions. Missing role values
block dependent actions; never import another repository's settings.

From the root, with dependencies already available, check guidance with
`python scripts/pe/guidance_checks.py check-categories`,
`pwsh -NoProfile -File .github/hooks/scripts/pe-check-repo-agnostic.ps1 -Summary -FailOnViolation`
and `python -m unittest discover -s scripts/pe/fixtures/align`. These do not authorize application tests.

For a legacy-only command, read its original file under `.copilot/legacy/` at the former
relative path and use it on request. Resolve old dependencies there first, then in the
current tree. Legacy material is not auto-loaded and cannot override current owner rules.
Previous health and staleness checks remain available on demand in `.github/hooks/scripts/`.

## Local conventions

### Content Area Prefixes

| Prefix | Area | Content type |
|---|---|---|
| `01.00-news/` | News | Date-prefixed articles (newest-first in nav) |
| `02.00-events/` | Events | Conference/event notes |
| `03.00-tech/` | Technology | Technical learning articles |
| `04.00-howto/` | How-to | Task-oriented guides |
| `05.00-issues/` | Issues | Problem/solution documentation |
| `06.00-idea/` | Ideas | Explorations and concepts |
| `90.00-travel/` | Travel | Travel documentation |
| `99.00-temp/` | Temporary | Scratch/working files |

### Rendering — Diginsight SmartDocs (external repository)

The renderer is **NOT in this repository**. It lives in `diginsight/smartdocs` as `Diginsight.SmartDocs.Web` (server host) + `.Client` (WASM) + `.Shared` (RCL).

- **Leftovers**: the `src/Learn.Web*` folders here are **stale build output only** (no source, git-ignored) — NEVER treat them as the renderer or try to build them
- **Rendering**: Markdig renders Markdown → HTML on demand — no static output, no `docs/` publish, no build step
- **Navigation**: built at runtime by `DynamicNavBuilder` (`/_nav` API) from the live content hierarchy — NOT a static file
- **Folder metadata**: optional per-folder `metadata.yml` (`label`/`short`/`icon`/`order`/`hidden`/`topbar-hidden`/`topbar-align`) drives the sidebar and top bar
- **File order in the sidebar**: derived from the numeric filename prefix; `order:` in `metadata.yml` applies to **folders only** — reordering files means renaming them
- **Top YAML in articles is renderer frontmatter** (title/author/date) — NEVER modify from validation prompts
- **Observability**: Diginsight (server project only)
- **Local testing**: run SmartDocs from **its own repository**, pointed at this content, in a **visible console window** (foreground, Ctrl+C-able) — never a hidden/background process
- **Validation (MANDATORY for any behavior/UI change)**: validate in a **visible browser** and record the run as a **validation-sequence markdown with screenshots** under the work item's `_validation/` folder. Full rules: `.github/instructions/testing-validation.instructions.md`.

### MetadataWatcher

A .NET tool (`src/MetadataWatcher/`) that watches for file changes and updates bottom validation metadata. Build tasks are defined in `.vscode/tasks.json`.

### Scripts

Utility scripts in `scripts/`:
- `check-links-enhanced.ps1` — Link validation
- `fix-encoding.ps1` — Encoding fixes for Markdown files

> **Legacy removed**: the retired Quarto machinery (`_quarto.yml`, `index.qmd`, `navigation.json`, `scripts/generate-navigation.ps1`, `header-includes.html`, `theme-*.scss`, `styles*.css`, `_filters/`, `_includes/`, and the disabled Quarto workflows) has been **removed**. The live site builds navigation at runtime from the content hierarchy; the local `docs/` folder is gitignored Quarto output and is not used.

---

## Cross-Cutting Conventions

These conventions are **specific to this repository** and not covered by general instruction/context files:

1. **Language**: Write in English (international audience)
2. **Images**: Store in `images/` subfolder within the article's folder
3. **Series articles**: Include prev/next navigation links in conclusions

### Instruction File Loading (CRITICAL)

ALWAYS — make sure that ALL instruction files whose `applyTo` pattern matches any file relevant to the current task are loaded into the system prompt so that rules from all matching files are applied simultaneously.
