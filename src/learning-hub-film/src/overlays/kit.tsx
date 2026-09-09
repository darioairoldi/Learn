import React from 'react';
import { interpolate, Easing } from 'remotion';
import { Rect } from '../anchors';
import { theme } from '../theme';
import { rectStyle } from '../components/Panel';

/** Eased 0..1 progress between two local frames. Pure function of the frame — no randomness. */
export const prog = (t: number, a: number, b: number) =>
  interpolate(t, [a, b], [0, 1], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
    easing: Easing.bezier(0.33, 0, 0.15, 1),
  });

/** Linear 0..1, for wipes that should not ease. */
export const lin = (t: number, a: number, b: number) =>
  interpolate(t, [a, b], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });

/**
 * A film annotation: a thin geometric outline drawn over a real control.
 * Deliberately not in the product's visual language, so it can never be mistaken for a control.
 */
export const AnnotBox: React.FC<{ r: Rect; p: number; colour?: string; radius?: number }> = ({
  r,
  p,
  colour = theme.teal,
  radius = 3,
}) => (
  <div
    style={{
      ...rectStyle(r),
      border: `2px solid ${colour}`,
      borderRadius: radius,
      opacity: p,
      transform: `scale(${0.985 + 0.015 * p})`,
      boxShadow: `0 0 0 6px ${colour}22`,
      pointerEvents: 'none',
    }}
  />
);

/** A left-to-right underline used to "paint on" a line of real content. */
export const Sweep: React.FC<{ r: Rect; p: number; colour?: string; thickness?: number }> = ({
  r,
  p,
  colour = theme.teal,
  thickness = 3,
}) => (
  <div style={{ ...rectStyle(r), pointerEvents: 'none' }}>
    <div
      style={{
        position: 'absolute',
        left: 0,
        bottom: -1,
        height: thickness,
        width: `${p * 100}%`,
        background: colour,
        borderRadius: thickness,
      }}
    />
  </div>
);

/** A translucent wash that reveals a region left-to-right. */
export const Wash: React.FC<{ r: Rect; p: number; colour?: string; alpha?: number }> = ({
  r,
  p,
  colour = theme.teal,
  alpha = 0.16,
}) => (
  <div style={{ ...rectStyle(r), overflow: 'hidden', pointerEvents: 'none' }}>
    <div style={{ position: 'absolute', inset: 0, width: `${p * 100}%`, background: colour, opacity: alpha }} />
  </div>
);

/** A leader line from an annotation out to the edge of the panel, for call-outs. */
export const Leader: React.FC<{ from: Rect; p: number; colour?: string }> = ({ from, p, colour = theme.teal }) => (
  <div
    style={{
      position: 'absolute',
      left: `${from[2] * 100}%`,
      top: `${((from[1] + from[3]) / 2) * 100}%`,
      width: `${p * 12}%`,
      height: 2,
      background: colour,
      pointerEvents: 'none',
    }}
  />
);

/** A small chip drawn in the film's language, used for counts and call-outs. */
export const Chip: React.FC<{
  r: Rect;
  p: number;
  label: string;
  colour?: string;
  bg?: string;
  size?: number;
}> = ({ r, p, label, colour = theme.navy, bg = theme.teal, size = 15 }) => (
  <div
    style={{
      ...rectStyle(r),
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      background: bg,
      color: colour,
      borderRadius: 999,
      fontFamily: theme.font,
      fontWeight: theme.weightSemi,
      fontSize: size,
      letterSpacing: 0.2,
      opacity: p,
      transform: `translateY(${(1 - p) * 4}px)`,
      whiteSpace: 'nowrap',
      pointerEvents: 'none',
    }}
  >
    {label}
  </div>
);

/** Cover a region with the capture's own background so replacement text can be drawn. */
export const Patch: React.FC<{ r: Rect; colour?: string; children?: React.ReactNode }> = ({
  r,
  colour = '#FFFFFF',
  children,
}) => (
  <div style={{ ...rectStyle(r), background: colour, pointerEvents: 'none' }}>{children}</div>
);
