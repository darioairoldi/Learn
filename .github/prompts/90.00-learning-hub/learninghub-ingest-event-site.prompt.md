---
name: learninghub-ingest-event-site
description: "Ingest a bounded public event sample using reusable adapters, private sources, reviewed recaps, and original title cards."
agent: event-ingestion
domain: learning-hub
tools: [view, powershell, ask_user]
version: "1.0.0"
goal: "Produce locally linked, evidence-based event recaps through the versioned ingestion pipeline."
scope:
  covers: ["Approved anonymous conference sample", "Private transcript/deck acquisition", "Original recap artwork and local navigation"]
  excludes: ["Video downloads", "Organizer artwork", "Unconfirmed bulk runs"]
boundaries:
  - "MUST follow the event-site-ingestion workflow and verify the declared private write peer."
  - "NEVER claim catalog completeness from a detail-only seed."
argument-hint: "Supply a public event URL, settings file, and optional Skip/Take sample."
---

# Ingest a public event site

## Purpose

Run the generic workflow through the [ingestion agent](../../agents/90.00-learning-hub/event-ingestion.agent.md), not a new event-specific script copy.

## Workflow

1. Enforce all YAML scope and boundaries with metadata precedence. Read [event-site-ingestion](../../skills/event-site-ingestion/SKILL.md).
2. Resolve the event settings, access review, private root, and bounded sample; confirm unknown sites and batches over 50.
3. Execute the skill's discovery → internal acquisition → reviewed recap → approved original-card batch → local index workflow. Summarize each phase's actual outcomes before proceeding.
4. Run the fixture suite and visible UI validation, then mark only verified plan items done.

## Output format

Report source/sample scope, published recaps, recap bases, transcript/deck statuses, original-card batch result, local navigation validation, and blockers. No private paths or signed asset links in public output.

## Test scenarios

- Informative page without captions → labelled recap rather than skipped merely for lacking a recording.
- Repeated display code with distinct occurrence IDs → separate stable paths.
- Missing permitted asset → actual failure/restriction status; page evidence remains usable.

## References

- [Command guide](../../../scripts/event-ingestion/readme.md)
- [Configuration contract](../../../.copilot/context/90.00-learning-hub/00-repository-configuration.md)
