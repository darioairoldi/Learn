import React from 'react';
import { interpolate } from 'remotion';
import { theme } from '../theme';
import { CAPTION_BAND, PANEL_BOX } from './Panel';

/**
 * On-screen typography. Words come only from the TEXT column of the script (constraint 4).
 * Drawn on the navy band, never over a light capture, so contrast is structural rather than hoped for:
 *   teal  #2DD4BF on navy #0F1B33 ≈ 9.4:1
 *   amber #F5A524 on navy #0F1B33 ≈ 7.8:1
 * Amber is used for exactly one caption in the film — "awaiting your approval".
 */
export const Caption: React.FC<{ text: string; t: number; amber?: boolean }> = ({ text, t, amber }) => {
  const opacity = interpolate(t, [0, 12], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const rise = interpolate(t, [0, 12], [6, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });

  return (
    <div
      style={{
        position: 'absolute',
        left: 0,
        right: 0,
        top: CAPTION_BAND.y,
        height: CAPTION_BAND.h,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        opacity,
        transform: `translateY(${rise}px)`,
      }}
    >
      <span
        style={{
          fontFamily: theme.font,
          fontSize: theme.captionSize,
          fontWeight: amber ? theme.weightSemi : theme.weightRegular,
          color: amber ? theme.amber : theme.teal,
          letterSpacing: 0.2,
          textAlign: 'center',
        }}
      >
        {text}
      </span>
    </div>
  );
};

/**
 * The CONCEPT pill (constraint 2). Exactly one overlay in this film carries it —
 * ValidationChip — because the status strip is real but the chip is not.
 *
 * Rendered at FRAME level, pinned to the top-right of the panel box, not inside the
 * capture's overlay layer: a focus-framed beat clips the image layer, which would push
 * the pill out of shot and silently break the constraint it exists to satisfy.
 */
export const ConceptPill: React.FC = () => (
  <div
    style={{
      position: 'absolute',
      left: PANEL_BOX.x + PANEL_BOX.w - 116,
      top: PANEL_BOX.y + 10,
      padding: '6px 13px',
      borderRadius: 999,
      background: 'rgba(0,0,0,0.7)',
      color: '#FFFFFF',
      fontFamily: theme.font,
      fontSize: 12,
      fontWeight: theme.weightSemi,
      letterSpacing: 1.6,
      textTransform: 'uppercase',
      lineHeight: 1,
    }}
  >
    Concept
  </div>
);
