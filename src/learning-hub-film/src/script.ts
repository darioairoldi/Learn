import { ASSETS } from './anchors';
import { sec } from './theme';

/**
 * The two-minute script, as typed data. Timings are edited HERE and nowhere else —
 * every Sequence in Video.tsx is derived from this table.
 *
 * `from`/`to` are seconds. The table is contiguous and ends at exactly 120.
 */
export type Fx =
  | 'counter-roll'
  | 'catalog-populate'
  | 'catalog-stars'
  | 'pipeline-reveal'
  | 'sidebar-fill'
  | 'notification-fill'
  | 'new-article-bold'
  | 'inline-source-anchor'
  | 'reference-cascade'
  | 'toc-reveal'
  | 'term-sweep'
  | 'term-hold'
  | 'validation-chip'
  | 'risk-stages'
  | 'risk-green'
  | 'risk-red-freeze'
  | 'bands-build'
  | 'smartdocs'
  | 'endcard'
  | 'none';

export interface Beat {
  id: string;
  act: number;
  from: number;
  to: number;
  /** Voiceover, for captions.srt. Empty string means silence. */
  vo: string;
  /** On-screen typography. Comes only from the TEXT column (constraint 4). */
  text?: string;
  /** Amber is reserved for "awaiting your approval" — the only amber text in the film. */
  textAmber?: boolean;
  asset?: string;
  fx: Fx;
  /** Panel scale at the start and end of the beat. Never exceeds 1.08 (constraint 6). */
  scale?: readonly [number, number];
  /**
   * Optional STATIC framing on a region of the capture, as a fractional rect.
   * Fine product text renders ~6px when a full page is contain-fitted into the panel box,
   * which is illegible. Framing the beat on its payload fixes that. This is a framing choice
   * applied before the beat starts — not a move — so the ≤1.08x scale rule still holds.
   */
  focus?: readonly [number, number, number, number];
  /** Nothing may move after this local second. Used for the 1:42 hold. */
  freezeAt?: number;
  /** Frames of black at the head of the beat. */
  blackHead?: number;
  /** Renders the CONCEPT pill at frame level for the whole beat (constraint 2). */
  concept?: boolean;
}

export const SCRIPT: Beat[] = [
  // ── Act 0 — the proof frame
  { id: 'a0-fade', act: 0, from: 0, to: 4, vo: '', asset: ASSETS.liveSite, fx: 'counter-roll', scale: [1.0, 1.02] },
  { id: 'a0-hook', act: 0, from: 4, to: 10, vo: 'Eleven hundred articles. None of them left to rot.', text: 'Learning Hub', asset: ASSETS.liveSite, fx: 'none', scale: [1.02, 1.08] },

  // ── Act 1 — gather
  { id: 'a1-catalog', act: 1, from: 10, to: 17, vo: 'It starts wherever you decide — the feeds and channels you actually trust.', text: 'gather · any source, any medium', asset: ASSETS.catalog, fx: 'catalog-populate', scale: [1.0, 1.04] },
  { id: 'a1-stars', act: 1, from: 17, to: 23, vo: "Catalogued, checked, and rated for what they're worth to you.", asset: ASSETS.catalog, fx: 'catalog-stars', scale: [1.0, 1.05], focus: [0.16, 0.18, 1.0, 0.78] },
  { id: 'a1-pipeline', act: 1, from: 23, to: 29, vo: 'Then it ingests events, catching new material the moment it appears.', asset: ASSETS.pipeline, fx: 'pipeline-reveal', scale: [1.0, 1.03] },
  { id: 'a1-session', act: 1, from: 29, to: 34, vo: 'Thirty-eight sessions from one conference track. None written by hand.', asset: ASSETS.session, fx: 'sidebar-fill', scale: [1.0, 1.05] },

  // ── Act 2 — keep
  { id: 'a2-notify', act: 2, from: 34, to: 40, vo: "And when something lands, you're told.", text: 'keep · sourced and classified', asset: ASSETS.notifications, fx: 'notification-fill', scale: [1.0, 1.04] },
  { id: 'a2-bold', act: 2, from: 40, to: 45, vo: "It's already read, already written up, and waiting in bold.", asset: ASSETS.newArticles, fx: 'new-article-bold', scale: [1.0, 1.04] },
  { id: 'a2-source', act: 2, from: 45, to: 52, vo: 'Every claim carries its source — not in a footnote, but where the claim is made.', asset: ASSETS.sourceId, fx: 'inline-source-anchor', scale: [1.0, 1.05] },
  { id: 'a2-refs', act: 2, from: 52, to: 60, vo: 'Official. Verified. Community. Unverified. A claim with one source is never dressed up as settled fact.', text: '📘  📗  📒  📕', asset: ASSETS.references, fx: 'reference-cascade', scale: [1.0, 1.05] },

  // ── Act 3 — enrich
  { id: 'a3-read', act: 3, from: 60, to: 66, vo: "Readability is checked too — not just whether it's true, but whether it lands.", text: 'enrich · developed, not stored', asset: ASSETS.readability, fx: 'toc-reveal', scale: [1.0, 1.04] },
  { id: 'a3-terms', act: 3, from: 66, to: 71, vo: 'Terms and concepts connect to what you already hold.', asset: ASSETS.terms, fx: 'term-sweep', scale: [1.0, 1.03] },
  { id: 'a3-gap', act: 3, from: 71, to: 76, vo: "And what you don't know yet surfaces as the next question.", asset: ASSETS.terms, fx: 'term-hold', scale: [1.0, 1.06], focus: [0.30, 0.42, 0.95, 0.62] },

  // ── Act 4 — stay true
  { id: 'a4-time', act: 4, from: 76, to: 82, vo: 'Then time passes. And this is the part nothing else does.', asset: ASSETS.liveSite, fx: 'none', scale: [1.0, 1.03], blackHead: 6 },
  { id: 'a4-stale', act: 4, from: 82, to: 89, vo: 'A claim you published in May stops being true. Nobody files a bug against a sentence.', asset: ASSETS.liveSite, fx: 'validation-chip', scale: [1.0, 1.04], focus: [0.0, 0.66, 1.0, 1.0], concept: true },
  { id: 'a4-score', act: 4, from: 89, to: 95, vo: 'The loop runs. Every change is scored for risk before anything moves.', asset: ASSETS.risk, fx: 'risk-stages', scale: [1.0, 1.03] },
  { id: 'a4-green', act: 4, from: 95, to: 99, vo: 'Most are safe — so they apply themselves.', text: 'most changes · autonomous', asset: ASSETS.risk, fx: 'risk-green', scale: [1.03, 1.05] },
  { id: 'a4-red', act: 4, from: 99, to: 104, vo: "This one isn't. So it stops.", text: 'awaiting your approval', textAmber: true, asset: ASSETS.risk, fx: 'risk-red-freeze', scale: [1.05, 1.05], freezeAt: 3 },

  // ── Act 5 — the platform
  { id: 'a5-live', act: 5, from: 104, to: 110, vo: 'All of it renders live — Markdown becomes a page on request.', text: 'no build step · live on the next request', asset: ASSETS.architecture, fx: 'bands-build', scale: [1.0, 1.04] },
  { id: 'a5-engine', act: 5, from: 110, to: 115, vo: 'The engine is Diginsight SmartDocs — hyperscale, dynamic, multi-source rendering.', text: 'open source · not ours to own', asset: ASSETS.smartdocs, fx: 'smartdocs', scale: [1.0, 1.04] },

  // ── Act 6 — close
  { id: 'a6-close', act: 6, from: 115, to: 120, vo: 'Own the loop — and the knowledge compounds.', text: 'Your sources. Your rules.', fx: 'endcard' },
];

/** 12-frame cross-dissolve within an act; hard cut between acts. */
export const DISSOLVE = 12;

export interface TimedBeat extends Beat {
  startFrame: number;
  endFrame: number;
  lengthFrames: number;
  /** Frames of overlap with the previous beat. 0 at an act boundary (hard cut). */
  pad: number;
}

export const TIMED: TimedBeat[] = SCRIPT.map((b, i) => {
  const prev = SCRIPT[i - 1];
  const isActStart = i === 0 || !prev || prev.act !== b.act;
  const pad = isActStart ? 0 : DISSOLVE;
  return {
    ...b,
    startFrame: sec(b.from),
    endFrame: sec(b.to),
    lengthFrames: sec(b.to) - sec(b.from),
    pad,
  };
});
