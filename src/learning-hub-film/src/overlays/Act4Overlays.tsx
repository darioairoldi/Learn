import React from 'react';
import { theme } from '../theme';
import { liveSite, risk, architecture, Rect } from '../anchors';
import { AnnotBox, Chip, prog } from './kit';
import { ConceptPill } from '../components/Caption';
import { rectStyle } from '../components/Panel';

/**
 * ValidationChip — the ONLY concept-tagged overlay in the film.
 * The bottom-right status strip is real; this chip is not, so it carries the CONCEPT pill
 * for the whole beat. It shows "Validated · 3 days ago" in green, then flips to
 * "Newer source available" in amber.
 */
export const ValidationChip: React.FC<{ t: number }> = ({ t }) => {
  const appear = prog(t, 8, 24);
  const flipped = t > 96;
  return (
    <Chip
      r={liveSite.chipSlot}
      p={appear}
      label={flipped ? 'Newer source available' : 'Validated · 3 days ago'}
      bg={flipped ? theme.amber : theme.green}
      colour={theme.navy}
      size={15}
    />
  );
};

/**
 * RiskRoute — the most important component in the film.
 *
 * Order is load-bearing: Detect, Assess, Propose reveal; the gate scores the change; the THICK
 * GREEN autonomous lane fires and reads as the normal case; only THEN does the thinner RED human
 * lane light for one higher-impact change, and everything freezes. Rendering red before green,
 * or without green, inverts the product's design (hard constraint 7).
 */
export const RiskStages: React.FC<{ t: number }> = ({ t }) => (
  <>
    {risk.stages.map((r, i) => (
      <AnnotBox key={i} r={r} p={prog(t, 4 + i * 14, 22 + i * 14)} />
    ))}
    <AnnotBox r={risk.gate} p={prog(t, 52, 74)} colour={theme.amber} />
  </>
);

/** The green autonomous route firing — thick, fast, confident. This is the default path. */
export const RiskGreen: React.FC<{ t: number }> = ({ t }) => {
  const p = prog(t, 2, 22);
  const glow = prog(t, 8, 30);
  return (
    <>
      {risk.stages.map((r, i) => (
        <AnnotBox key={i} r={r} p={1} />
      ))}
      <AnnotBox r={risk.gate} p={1} colour={theme.amber} />
      <div style={{ ...rectStyle(risk.greenLane), overflow: 'hidden', pointerEvents: 'none' }}>
        <div
          style={{
            position: 'absolute',
            inset: 0,
            border: `5px solid ${theme.green}`,
            borderRadius: 6,
            opacity: glow,
            boxShadow: `0 0 0 10px ${theme.green}33`,
          }}
        />
        <div
          style={{
            position: 'absolute',
            left: 0,
            top: 0,
            bottom: 0,
            width: `${p * 100}%`,
            background: theme.green,
            opacity: 0.22,
          }}
        />
      </div>
    </>
  );
};

/**
 * The exception: the red human lane lights AFTER the green one has already fired, then
 * everything freezes. All motion completes by local frame 90 (1:42) so the hold is dead still.
 */
export const RiskRedFreeze: React.FC<{ t: number }> = ({ t }) => {
  const red = prog(t, 4, 46);
  const pulse = prog(t, 46, 78);
  return (
    <>
      {risk.stages.map((r, i) => (
        <AnnotBox key={i} r={r} p={1} />
      ))}
      <AnnotBox r={risk.gate} p={1} colour={theme.amber} />
      <div style={{ ...rectStyle(risk.greenLane), pointerEvents: 'none' }}>
        <div
          style={{
            position: 'absolute',
            inset: 0,
            border: `5px solid ${theme.green}`,
            borderRadius: 6,
            opacity: 0.35,
          }}
        />
      </div>
      <div style={{ ...rectStyle(risk.redLane), overflow: 'hidden', pointerEvents: 'none' }}>
        <div
          style={{
            position: 'absolute',
            inset: 0,
            border: `4px solid ${theme.red}`,
            borderRadius: 6,
            opacity: red,
            boxShadow: `0 0 0 ${8 * pulse}px ${theme.red}22`,
          }}
        />
        <div
          style={{
            position: 'absolute',
            left: 0,
            top: 0,
            bottom: 0,
            width: `${red * 100}%`,
            background: theme.red,
            opacity: 0.18,
          }}
        />
      </div>
    </>
  );
};

/** BandsBuild — the three bands build bottom-to-top, then the loop arrows light in order. */
export const BandsBuild: React.FC<{ t: number }> = ({ t }) => (
  <>
    {architecture.bands.map((r, i) => (
      <AnnotBox key={i} r={r} p={prog(t, 4 + i * 12, 24 + i * 12)} />
    ))}
    {architecture.loopArrows.map((r, i) => {
      const colour = [theme.magenta, theme.green, theme.amber][i];
      return (
        <div
          key={i}
          style={{
            ...rectStyle(r as Rect),
            background: colour,
            opacity: prog(t, 54 + i * 10, 70 + i * 10) * 0.55,
            borderRadius: 3,
            pointerEvents: 'none',
          }}
        />
      );
    })}
  </>
);

/** SmartDocs — a single quiet call-out on the README claim line. */
export const SmartDocsMark: React.FC<{ t: number }> = ({ t }) => (
  <AnnotBox r={[0.055, 0.905, 0.760, 0.945] as Rect} p={prog(t, 16, 38)} />
);
