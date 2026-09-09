import React from 'react';
import { theme } from '../theme';
import { liveSite, session, newArticles, pipeline as pipelineA, catalogRows, catalog, Rect } from '../anchors';
import { AnnotBox, Chip, Sweep, Wash, prog, lin } from './kit';
import { rectStyle } from '../components/Panel';

/**
 * CounterRoll — the status-bar total counts up to 1,133 and settles.
 *
 * The status text renders only a few pixels tall at panel scale, so the number is ALSO
 * called out as a film annotation: a teal outline on the real control, and a large numeral
 * beside it. The annotation is deliberately in the film's language, not the product's.
 */
export const CounterRoll: React.FC<{ t: number }> = ({ t }) => {
  const box = prog(t, 18, 34);
  const roll = lin(t, 24, 84);
  const n = Math.round(1133 * roll);
  return (
    <>
      <AnnotBox r={liveSite.totalLine} p={box} />
      <Chip
        r={[0.105, 0.9700, 0.235, 1.0] as Rect}
        p={box}
        label={`${n.toLocaleString('en-US')} articles`}
        size={16}
      />
    </>
  );
};

/**
 * CatalogPopulate — catalog rows reveal top-to-bottom, 200ms apart. Real UI: the table,
 * the star ratings and the status cells all exist in the capture; the overlay only reveals them.
 */
export const CatalogPopulate: React.FC<{ t: number }> = ({ t }) => (
  <>
    {catalogRows.map((r, i) => (
      <Wash key={i} r={r} p={prog(t, 10 + i * 6, 28 + i * 6)} alpha={0.14} />
    ))}
  </>
);

/** CatalogStars — each row's star rating fills left to right, then its status cell resolves. */
export const CatalogStars: React.FC<{ t: number }> = ({ t }) => (
  <>
    {catalogRows.map((r, i) => {
      const stars: Rect = [catalog.statusCol[0], r[1] + 0.004, catalog.statusCol[1], r[1] + 0.020];
      const status: Rect = [catalog.statusCol[0], r[1], catalog.statusCol[1], r[3]];
      return (
        <React.Fragment key={i}>
          <Sweep r={stars} p={prog(t, 6 + i * 8, 26 + i * 8)} colour={theme.amber} thickness={3} />
          <AnnotBox r={status} p={prog(t, 18 + i * 8, 34 + i * 8)} colour={theme.green} />
        </React.Fragment>
      );
    })}
  </>
);

/** PipelineReveal — the five columns wipe in left-to-right on a 0.35s stagger. */
export const PipelineReveal: React.FC<{ t: number }> = ({ t }) => (
  <>
    {pipelineA.columns.map((c, i) => {
      const p = prog(t, 4 + i * 10, 22 + i * 10);
      return (
        <div key={i} style={{ ...rectStyle(c), overflow: 'hidden', pointerEvents: 'none' }}>
          <div
            style={{
              position: 'absolute',
              inset: 0,
              background: theme.navy,
              opacity: 0.82 * (1 - p),
            }}
          />
          <div
            style={{
              position: 'absolute',
              left: 0,
              right: 0,
              bottom: 0,
              height: 3,
              background: theme.teal,
              transform: `scaleX(${p})`,
              transformOrigin: 'left',
            }}
          />
        </div>
      );
    })}
  </>
);

/** SidebarFill — session rows reveal in sequence; the footer counter is called out at 38. */
export const SidebarFill: React.FC<{ t: number }> = ({ t }) => {
  const rows = 14;
  const list = session.sidebarList;
  const h = (list[3] - list[1]) / rows;
  return (
    <>
      {Array.from({ length: rows }).map((_, i) => {
        const r: Rect = [list[0], list[1] + i * h, list[2], list[1] + (i + 1) * h];
        const p = prog(t, 2 + i * 3, 14 + i * 3);
        return (
          <div key={i} style={{ ...rectStyle(r), pointerEvents: 'none' }}>
            <div style={{ position: 'absolute', inset: 0, background: '#FFFFFF', opacity: 1 - p }} />
          </div>
        );
      })}
      <AnnotBox r={session.footerCounter} p={prog(t, 78, 96)} />
    </>
  );
};

/** NewArticleBold — a row slides in at the top of the list with a 3px amber left rule. */
export const NewArticleBold: React.FC<{ t: number }> = ({ t }) => {
  const p = prog(t, 6, 26);
  const r = newArticles.firstRow;
  return (
    <>
      <div
        style={{
          ...rectStyle([r[0], r[1], r[0] + 0.004, r[3]] as Rect),
          background: theme.amber,
          opacity: p,
          pointerEvents: 'none',
        }}
      />
      <Wash r={r} p={p} colour={theme.amber} alpha={0.14} />
      <AnnotBox r={r} p={prog(t, 14, 30)} colour={theme.amber} />
    </>
  );
};
