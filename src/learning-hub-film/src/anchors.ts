/**
 * Overlay anchors.
 *
 * Every rect is expressed as a FRACTION of its capture's own width/height, measured from the
 * real pixels of that capture (see the production kit). Fractions are used so an overlay lands
 * on the real control regardless of how the panel is scaled into the 1920x1080 frame.
 *
 * rect = [x0, y0, x1, y1] as fractions in 0..1.
 */
export type Rect = readonly [number, number, number, number];

export const ASSETS = {
  liveSite: '001.01-learn-site-cropped.png',
  catalog: '001.03d-links-validation-correction.png',
  pipeline: '05-events-ingestion.png',
  session: '001.02-conference-scraping-cropped.png',
  newArticles: '001.03-new-articles.png',
  sourceId: '001.03b-source-identification.png',
  references: '001.03a-validated-references.png',
  readability: '001.05-readability-understandability-check.png',
  terms: '001.03c-terms-and-concepts-highlighting.png',
  notifications: '001.04-notifications.png',
  risk: '02-autonomous actions.png',
  architecture: '001.01-learning-hub-architecture.v1.png',
  smartdocs: '03. diginsight smartdocs-cropped.png',
} as const;

/** Native pixel size of each capture, read from the files themselves. */
export const NATIVE: Record<string, readonly [number, number]> = {
  [ASSETS.liveSite]: [1638, 1234],
  [ASSETS.catalog]: [1487, 1242],
  [ASSETS.pipeline]: [1452, 873],
  [ASSETS.session]: [1639, 1210],
  [ASSETS.newArticles]: [1234, 798],
  [ASSETS.sourceId]: [1219, 975],
  [ASSETS.references]: [1109, 652],
  [ASSETS.readability]: [1225, 1196],
  [ASSETS.terms]: [1232, 1249],
  [ASSETS.notifications]: [594, 482],
  [ASSETS.risk]: [813, 450],
  [ASSETS.architecture]: [1341, 752],
  [ASSETS.smartdocs]: [880, 1030],
};

/** 001.01 — status strip. Measured: "Total: 1,133 articles" x20-131 y1215-1224 of 1638x1234. */
export const liveSite = {
  totalLine: [0.008, 0.9805, 0.098, 0.9968] as Rect,
  wordsLine: [0.9401, 0.9805, 0.9902, 0.9968] as Rect,
  /** ValidationChip sits in the existing strip, to the left of the word count. */
  chipSlot: [0.735, 0.9789, 0.930, 0.9976] as Rect,
} as const;

/** 001.04 — notification panel. Measured on 594x482. */
export const notifications = {
  panel: [0.3872, 0.1411, 1.0, 1.0] as Rect,
  bell: [0.8451, 0.0498, 0.8889, 0.1017] as Rect,
  header: [0.4141, 0.1763, 0.9529, 0.1992] as Rect,
  totalLabel: [0.4124, 0.2656, 0.5400, 0.2946] as Rect,
  /** Where the three discovery rows are drawn. */
  listArea: [0.3940, 0.3100, 0.9950, 0.6900] as Rect,
  /** "There are no notifications available." — covered once rows arrive. */
  emptyText: [0.3940, 0.5900, 0.9950, 0.6900] as Rect,
} as const;

/** 001.02 — conference session. */
export const session = {
  sidebarList: [0.020, 0.245, 0.240, 0.940] as Rect,
  footerCounter: [0.012, 0.9620, 0.180, 0.9930] as Rect,
} as const;

/** 001.03 — new-articles sidebar. First list row measured at y243-301 of 798. */
export const newArticles = {
  firstRow: [0.014, 0.3020, 0.315, 0.3800] as Rect,
  listTop: [0.014, 0.2950, 0.315, 0.3850] as Rect,
} as const;

/** 001.03b — the Source line sits directly beneath the claim it supports. */
export const sourceId = {
  claimPara: [0.290, 0.5620, 0.930, 0.6300] as Rect,
  sourceLine: [0.290, 0.6420, 0.930, 0.6900] as Rect,
  officialMark: [0.560, 0.6430, 0.680, 0.6760] as Rect,
} as const;

/** 001.03a — published references, one band per entry. */
export const references = {
  items: [
    [0.100, 0.4880, 0.640, 0.5400],
    [0.100, 0.5460, 0.520, 0.5980],
    [0.100, 0.6040, 0.470, 0.6560],
    [0.100, 0.6620, 0.600, 0.7140],
  ] as Rect[],
} as const;

/** 001.05 — the in-content table of contents block. */
export const readability = {
  tocBlock: [0.230, 0.4300, 0.640, 0.7100] as Rect,
  tocRows: 8,
  claims: [0.230, 0.1400, 0.960, 0.3400] as Rect,
} as const;

/**
 * 001.03c — the four highlighted lead-ins, auto-detected from the pale-yellow
 * highlight colour rgb(254,249,199) using run-length matching so ClearType text
 * fringes are excluded. The fourth is "Gaps made visible", which the sweep holds on.
 */
export const terms = {
  highlights: [
    [0.3985, 0.4604, 0.5422, 0.4764],
    [0.3985, 0.5012, 0.4643, 0.5172],
    [0.3985, 0.5220, 0.5560, 0.5380],
    [0.3985, 0.5629, 0.5105, 0.5789],
  ] as Rect[],
  /** index of the "Gaps made visible" bullet — the sweep must finish here. */
  gapIndex: 3,
} as const;

/** 001.03d — the source catalog table. Rows measured against the 1487x1242 capture. */
export const catalog = {
  table: [0.308, 0.400, 0.790, 0.955] as Rect,
  /** The "Status Information" column holds the star rating and the feed status. */
  statusCol: [0.683, 0.787] as const,
} as const;

/** One rect per visible catalog row. */
export const catalogRows: Rect[] = [
  [0.308, 0.416, 0.790, 0.481],
  [0.308, 0.488, 0.790, 0.547],
  [0.308, 0.553, 0.790, 0.612],
  [0.308, 0.625, 0.790, 0.703],
  [0.308, 0.722, 0.790, 0.781],
  [0.308, 0.794, 0.790, 0.859],
  [0.308, 0.886, 0.790, 0.950],
];

/** 05-events — five pipeline columns, left to right. */
export const pipeline = {
  columns: [
    [0.035, 0.130, 0.245, 0.960],
    [0.262, 0.130, 0.472, 0.960],
    [0.489, 0.130, 0.699, 0.960],
    [0.700, 0.130, 0.895, 0.960],
    [0.905, 0.130, 0.975, 0.960],
  ] as Rect[],
} as const;

/** 02-autonomous — stages, then the two routes. Autonomy is the default: green fires first. */
export const risk = {
  stages: [
    [0.052, 0.200, 0.252, 0.520],
    [0.273, 0.200, 0.475, 0.520],
    [0.492, 0.200, 0.692, 0.520],
  ] as Rect[],
  gate: [0.748, 0.200, 0.955, 0.520] as Rect,
  greenLane: [0.048, 0.588, 0.740, 0.840] as Rect,
  redLane: [0.048, 0.852, 0.740, 0.962] as Rect,
} as const;

/** architecture — three bands, built bottom to top, then the loop arrows light. */
export const architecture = {
  bands: [
    [0.030, 0.830, 0.706, 0.950],
    [0.030, 0.370, 0.706, 0.825],
    [0.030, 0.130, 0.706, 0.355],
  ] as Rect[],
  loopArrows: [
    [0.043, 0.380, 0.062, 0.800],
    [0.066, 0.380, 0.085, 0.800],
    [0.100, 0.780, 0.150, 0.830],
  ] as Rect[],
} as const;
