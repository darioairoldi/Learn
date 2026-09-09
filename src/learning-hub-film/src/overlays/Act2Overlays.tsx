import React from 'react';
import { theme } from '../theme';
import { notifications, sourceId, references, readability, terms, Rect } from '../anchors';
import { AnnotBox, Patch, Sweep, prog, lin } from './kit';
import { rectStyle } from '../components/Panel';

/**
 * NotificationFill — the bell badge counts 0 -> 1 -> 3, the header total changes
 * "0 total" to "3 total", and three DISCOVERY rows slide in 200ms apart.
 *
 * No CONCEPT pill: the panel is real UI and the trigger (new content discovered) is real,
 * so only the row text is illustrative — which the living-screenshot rule permits silently.
 */
const ROWS = [
  ['Discovered', 'Build 2026 catalog added 47 sessions', '2h'],
  ['Matched', '6 of them hit your declared interests', '2h'],
  ['Ready', '"KEY01: Microsoft Build opening keynote" — analysed', '1h'],
] as const;

export const NotificationFill: React.FC<{ t: number }> = ({ t }) => {
  const badgeCount = t < 20 ? 0 : t < 34 ? 1 : 3;
  const badgeP = prog(t, 18, 30);
  const list = notifications.listArea;
  const rowH = (list[3] - list[1]) / 3;

  return (
    <>
      {/* bell badge */}
      <div
        style={{
          position: 'absolute',
          left: `${(notifications.bell[2] - 0.012) * 100}%`,
          top: `${(notifications.bell[1] - 0.006) * 100}%`,
          width: 22,
          height: 22,
          borderRadius: 999,
          background: theme.amber,
          color: theme.navy,
          fontFamily: theme.font,
          fontWeight: theme.weightSemi,
          fontSize: 13,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          opacity: badgeCount === 0 ? 0 : badgeP,
          transform: `scale(${0.8 + 0.2 * badgeP})`,
        }}
      >
        {badgeCount}
      </div>

      {/* header total: cover "0 total", write "3 total" */}
      {t > 30 ? (
        <Patch r={notifications.totalLabel}>
          <span
            style={{
              position: 'absolute',
              left: 0,
              top: '4%',
              fontFamily: theme.font,
              fontSize: 13,
              color: '#3A3A3A',
            }}
          >
            3 total
          </span>
        </Patch>
      ) : null}

      {/* cover the "no notifications available" line once rows arrive */}
      {t > 24 ? <Patch r={notifications.emptyText} /> : null}

      {/* the three discovery rows */}
      {ROWS.map((row, i) => {
        const p = prog(t, 24 + i * 6, 42 + i * 6);
        const r: Rect = [list[0], list[1] + i * rowH, list[2], list[1] + (i + 1) * rowH];
        return (
          <div
            key={i}
            style={{
              ...rectStyle(r),
              opacity: p,
              transform: `translateY(${(1 - p) * 8}px)`,
              borderBottom: '1px solid #E6E6E6',
              background: '#FFFFFF',
              display: 'flex',
              alignItems: 'center',
              padding: '0 3%',
              boxSizing: 'border-box',
              fontFamily: theme.font,
              pointerEvents: 'none',
            }}
          >
            <span style={{ fontSize: 13, fontWeight: theme.weightSemi, color: theme.navy, width: '22%' }}>
              {row[0]}
            </span>
            <span style={{ fontSize: 13, color: '#3A3A3A', flex: 1 }}>{row[1]}</span>
            <span style={{ fontSize: 12, color: '#5A6170' }}>{row[2]}</span>
          </div>
        );
      })}
    </>
  );
};

/**
 * InlineSourceAnchor — a thin teal connector runs from the claim paragraph DOWN to the
 * "Source:" line beneath it, making the adjacency the point, then the [Official] marker pops.
 * The connector is a film annotation: thin, teal, geometric.
 */
export const InlineSourceAnchor: React.FC<{ t: number }> = ({ t }) => {
  const claim = prog(t, 4, 20);
  const link = prog(t, 20, 40);
  const mark = prog(t, 40, 58);
  const x = sourceId.claimPara[0] - 0.018;
  const y0 = sourceId.claimPara[1];
  const y1 = (sourceId.sourceLine[1] + sourceId.sourceLine[3]) / 2;

  return (
    <>
      <AnnotBox r={sourceId.claimPara} p={claim} />
      <div
        style={{
          position: 'absolute',
          left: `${x * 100}%`,
          top: `${y0 * 100}%`,
          width: 2,
          height: `${(y1 - y0) * link * 100}%`,
          background: theme.teal,
          pointerEvents: 'none',
        }}
      />
      <div
        style={{
          position: 'absolute',
          left: `${x * 100}%`,
          top: `${y1 * 100}%`,
          width: `${(sourceId.claimPara[0] - x) * link * 100}%`,
          height: 2,
          background: theme.teal,
          pointerEvents: 'none',
        }}
      />
      <AnnotBox r={sourceId.sourceLine} p={link} />
      <AnnotBox r={sourceId.officialMark} p={mark} colour={theme.green} />
    </>
  );
};

/** ReferenceCascade — each reference underlines left-to-right, then its classification chip pops. */
export const ReferenceCascade: React.FC<{ t: number }> = ({ t }) => (
  <>
    {references.items.map((r, i) => (
      <React.Fragment key={i}>
        <Sweep r={r} p={prog(t, 8 + i * 11, 30 + i * 11)} />
        <AnnotBox
          r={[r[2] + 0.012, r[1], r[2] + 0.105, r[3]] as Rect}
          p={prog(t, 22 + i * 11, 38 + i * 11)}
          colour={theme.green}
        />
      </React.Fragment>
    ))}
  </>
);

/** TocReveal — the checked structure draws itself, then the highlighted claims fade up. */
export const TocReveal: React.FC<{ t: number }> = ({ t }) => {
  const b = readability.tocBlock;
  const h = (b[3] - b[1]) / readability.tocRows;
  return (
    <>
      {Array.from({ length: readability.tocRows }).map((_, i) => {
        const r: Rect = [b[0], b[1] + i * h, b[2], b[1] + (i + 1) * h];
        return <Sweep key={i} r={r} p={prog(t, 6 + i * 4, 22 + i * 4)} thickness={2} />;
      })}
      <AnnotBox r={readability.claims} p={prog(t, 46, 70)} colour={theme.amber} />
    </>
  );
};

/**
 * TermSweep — the existing yellow highlights paint on left-to-right in reading order and
 * finish on "Gaps made visible". Nothing is drawn over that bullet's text: the film's gap
 * claim is proved by the product's own words.
 */
export const TermSweep: React.FC<{ t: number; hold?: boolean }> = ({ t, hold }) => (
  <>
    {terms.highlights.map((r, i) => {
      const start = 6 + i * 14;
      const p = hold ? 1 : prog(t, start, start + 20);
      const isGap = i === terms.gapIndex;
      return (
        <React.Fragment key={i}>
          <Sweep r={r} p={p} colour={theme.teal} thickness={3} />
          {isGap ? <AnnotBox r={r} p={hold ? prog(t, 4, 24) : prog(t, start + 16, start + 30)} /> : null}
        </React.Fragment>
      );
    })}
  </>
);
