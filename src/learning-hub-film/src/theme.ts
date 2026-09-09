/**
 * Design tokens. Sampled from the product and the architecture diagram — never invented.
 *
 * Colour grammar, never broken:
 *   amber = alive or needs you | grey = stale | teal = connected | green = resolved
 */
export const theme = {
  navy: '#0F1B33',
  teal: '#2DD4BF',
  magenta: '#E8447F',
  green: '#3FA45B',
  amber: '#F5A524',
  grey: '#8A93A3',
  red: '#C4344A',

  /** Sampled from the top bar of 001.03-new-articles.png — rgb(38,111,230). Never approximate. */
  productBlue: '#266FE6',

  font: '"Segoe UI", system-ui, -apple-system, "Helvetica Neue", Arial, sans-serif',
  weightRegular: 400,
  weightSemi: 600,

  /** Caption size at 1080p. */
  captionSize: 44,

  /** Scrim opacity applied behind any capture that carries TEXT (constraint 5). */
  scrimOpacity: 0.3,
} as const;

export const FPS = 30;
export const WIDTH = 1920;
export const HEIGHT = 1080;
export const DURATION_FRAMES = 3600;

/** Seconds -> frames. Timings live in script.ts; this is the only conversion. */
export const sec = (s: number) => Math.round(s * FPS);
