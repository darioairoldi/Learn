import React from 'react';
import { AbsoluteFill, Img, staticFile, interpolate } from 'remotion';
import { NATIVE, Rect } from '../anchors';
import { theme } from '../theme';

/** Frame geometry. The capture never fills the frame — the bottom band stays navy so
 *  caption text is drawn on navy, not on a light UI. That is what makes 4.5:1 achievable. */
export const PANEL_BOX = { x: 200, y: 44, w: 1520, h: 800 } as const;
export const CAPTION_BAND = { y: 876, h: 168 } as const;

export interface Box {
  left: number;
  top: number;
  width: number;
  height: number;
}

/** Contain-fit a native image into PANEL_BOX, then apply the beat's scale. */
export const fitBox = (src: string, scale: number): Box => {
  const [nw, nh] = NATIVE[src] ?? [16, 9];
  const k = Math.min(PANEL_BOX.w / nw, PANEL_BOX.h / nh) * scale;
  const width = nw * k;
  const height = nh * k;
  return {
    left: PANEL_BOX.x + (PANEL_BOX.w - width) / 2,
    top: PANEL_BOX.y + (PANEL_BOX.h - height) / 2,
    width,
    height,
  };
};

/** Convert a fractional anchor rect into CSS inside the overlay layer. */
export const rectStyle = (r: Rect): React.CSSProperties => ({
  position: 'absolute',
  left: `${r[0] * 100}%`,
  top: `${r[1] * 100}%`,
  width: `${(r[2] - r[0]) * 100}%`,
  height: `${(r[3] - r[1]) * 100}%`,
});

export interface PanelProps {
  src: string;
  /** Local frame within the beat, already freeze-clamped by the caller. */
  t: number;
  lengthFrames: number;
  scale: readonly [number, number];
  /** Optional static framing on a region of the capture (fractional rect). */
  focus?: readonly [number, number, number, number];
  children?: React.ReactNode;
}

/**
 * A capture rendered as a floating panel on the navy field, with an overlay layer that
 * shares the image's exact box so fractional anchors land on the real control.
 *
 * When `focus` is given the panel is framed on that region of the capture. The overlay layer
 * still spans the FULL image, so anchors remain valid and simply fall outside the visible
 * window when they are not part of the focused region.
 */
export const Panel: React.FC<PanelProps> = ({ src, t, lengthFrames, scale, focus, children }) => {
  const s = interpolate(t, [0, Math.max(1, lengthFrames)], [scale[0], scale[1]], {
    extrapolateLeft: 'clamp',
    extrapolateRight: 'clamp',
  });

  const [nw, nh] = NATIVE[src] ?? [16, 9];

  // Fit either the whole image or the focus region into PANEL_BOX.
  const fw = focus ? (focus[2] - focus[0]) * nw : nw;
  const fh = focus ? (focus[3] - focus[1]) * nh : nh;
  const k = Math.min(PANEL_BOX.w / fw, PANEL_BOX.h / fh) * s;

  const imgW = nw * k;
  const imgH = nh * k;

  // Position so the focus region (or the whole image) is centred in PANEL_BOX.
  const cx = focus ? ((focus[0] + focus[2]) / 2) * imgW : imgW / 2;
  const cy = focus ? ((focus[1] + focus[3]) / 2) * imgH : imgH / 2;

  const winW = Math.min(PANEL_BOX.w, focus ? fw * k : imgW);
  const winH = Math.min(PANEL_BOX.h, focus ? fh * k : imgH);

  return (
    <AbsoluteFill>
      <div
        style={{
          position: 'absolute',
          left: PANEL_BOX.x + (PANEL_BOX.w - winW) / 2,
          top: PANEL_BOX.y + (PANEL_BOX.h - winH) / 2,
          width: winW,
          height: winH,
          boxShadow: '0 24px 80px rgba(0,0,0,0.55)',
          overflow: 'hidden',
          borderRadius: 6,
          background: '#FFFFFF',
        }}
      >
        <div
          style={{
            position: 'absolute',
            left: winW / 2 - cx,
            top: winH / 2 - cy,
            width: imgW,
            height: imgH,
          }}
        >
          <Img src={staticFile(src)} style={{ width: '100%', height: '100%', display: 'block' }} />
          <div style={{ position: 'absolute', inset: 0 }}>{children}</div>
        </div>
      </div>
    </AbsoluteFill>
  );
};
