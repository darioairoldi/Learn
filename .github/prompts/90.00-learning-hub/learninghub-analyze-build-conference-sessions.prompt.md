---
name: learninghub-analyze-build-conference-sessions
description: "Compatibility redirect to the generic event-site ingestion workflow; preserves the old Build command name."
agent: event-ingestion
domain: learning-hub
tools: [view, powershell, ask_user]
version: "2.0.0"
goal: "Route existing Build ingestion requests to the single generic event workflow."
scope:
  covers: ["Compatibility routing for Build ingestion requests"]
  excludes: ["Independent ingestion policy", "Video processing", "Organizer artwork"]
boundaries:
  - "MUST use the generic entry point and its event-site-ingestion skill."
argument-hint: "Supply a public Build session/catalog URL and an optional bounded sample."
---

# Build ingestion compatibility command

## Purpose

This command delegates to [learninghub-ingest-event-site](learninghub-ingest-event-site.prompt.md). It no longer owns a separate media, summary, or configuration policy.

## Workflow

1. Enforce YAML scope and boundaries with metadata precedence.
2. Load the generic entry point and [event-site-ingestion](../../skills/event-site-ingestion/SKILL.md).
3. Use the Build configuration profile and supplied URL, then follow the generic workflow without expanding the requested batch.

## Output format

Use the generic entry point's outcome report, including actual coverage and pending validations.

## Test scenarios

- Existing Build command invocation → generic pipeline and canonical `Repository:ExternalRepositoryFolders`.
- Missing transcript → substantive page evidence remains eligible.
- Existing session tree → preserve paths, author edits, and repeat folders.
