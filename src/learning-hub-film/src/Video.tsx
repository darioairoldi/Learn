import React from 'react';
import { AbsoluteFill, Sequence, useCurrentFrame, interpolate } from 'remotion';
import { TIMED, TimedBeat } from './script';
import { theme, FPS, DURATION_FRAMES } from './theme';
import { Panel } from './components/Panel';
import { Caption, ConceptPill } from './components/Caption';
import {
  CounterRoll,
  CatalogPopulate,
  CatalogStars,
  PipelineReveal,
  SidebarFill,
  NewArticleBold,
} from './overlays/Act1Overlays';
import {
  NotificationFill,
  InlineSourceAnchor,
  ReferenceCascade,
  TocReveal,
  TermSweep,
} from './overlays/Act2Overlays';
import {
  ValidationChip,
  RiskStages,
  RiskGreen,
  RiskRedFreeze,
  BandsBuild,
  SmartDocsMark,
} from './overlays/Act4Overlays';

const EndCard: React.FC<{ t: number; text?: string }> = ({ t, text }) => {
  const a = interpolate(t, [6, 26], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  const b = interpolate(t, [40, 62], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });
  return (
    <AbsoluteFill
      style={{ alignItems: 'center', justifyContent: 'center', flexDirection: 'column', gap: 34 }}
    >
      <span
        style={{
          fontFamily: theme.font,
          fontSize: 46,
          color: theme.teal,
          opacity: a,
          transform: `translateY(${(1 - a) * 6}px)`,
        }}
      >
        {text}
      </span>
      <span
        style={{
          fontFamily: theme.font,
          fontSize: 84,
          fontWeight: theme.weightSemi,
          color: '#FFFFFF',
          opacity: b,
          transform: `translateY(${(1 - b) * 6}px)`,
        }}
      >
        Learning Hub
      </span>
    </AbsoluteFill>
  );
};

/** Overlay router. `t` is already freeze-clamped by BeatView. */
const Fx: React.FC<{ beat: TimedBeat; t: number }> = ({ beat, t }) => {
  switch (beat.fx) {
    case 'counter-roll':
      return <CounterRoll t={t} />;
    case 'catalog-populate':
      return <CatalogPopulate t={t} />;
    case 'catalog-stars':
      return <CatalogStars t={t} />;
    case 'pipeline-reveal':
      return <PipelineReveal t={t} />;
    case 'sidebar-fill':
      return <SidebarFill t={t} />;
    case 'notification-fill':
      return <NotificationFill t={t} />;
    case 'new-article-bold':
      return <NewArticleBold t={t} />;
    case 'inline-source-anchor':
      return <InlineSourceAnchor t={t} />;
    case 'reference-cascade':
      return <ReferenceCascade t={t} />;
    case 'toc-reveal':
      return <TocReveal t={t} />;
    case 'term-sweep':
      return <TermSweep t={t} />;
    case 'term-hold':
      return <TermSweep t={t} hold />;
    case 'validation-chip':
      return <ValidationChip t={t} />;
    case 'risk-stages':
      return <RiskStages t={t} />;
    case 'risk-green':
      return <RiskGreen t={t} />;
    case 'risk-red-freeze':
      return <RiskRedFreeze t={t} />;
    case 'bands-build':
      return <BandsBuild t={t} />;
    case 'smartdocs':
      return <SmartDocsMark t={t} />;
    default:
      return null;
  }
};

const BeatView: React.FC<{ beat: TimedBeat }> = ({ beat }) => {
  const frame = useCurrentFrame();

  // The Sequence starts `pad` frames early to create the cross-dissolve, so animation time
  // is measured from the beat's true start.
  const raw = frame - beat.pad;

  // Freeze: after freezeAt seconds nothing in this beat may move.
  const t = beat.freezeAt === undefined ? raw : Math.min(raw, Math.round(beat.freezeAt * FPS));

  const fade =
    beat.pad > 0
      ? interpolate(frame, [0, beat.pad], [0, 1], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' })
      : 1;

  const blackHead =
    beat.blackHead && frame < beat.blackHead
      ? 1 - interpolate(frame, [0, beat.blackHead], [0, 1], { extrapolateRight: 'clamp' })
      : 0;

  return (
    <AbsoluteFill style={{ opacity: fade }}>
      {beat.asset ? (
        <Panel
          src={beat.asset}
          t={t}
          lengthFrames={beat.lengthFrames}
          scale={beat.scale ?? [1, 1]}
          focus={beat.focus}
        >
          <Fx beat={beat} t={t} />
        </Panel>
      ) : (
        <EndCard t={t} text={beat.text} />
      )}

      {beat.concept ? <ConceptPill /> : null}

      {beat.asset && beat.text ? <Caption text={beat.text} t={t} amber={beat.textAmber} /> : null}

      {blackHead > 0 ? (
        <AbsoluteFill style={{ background: '#000000', opacity: blackHead }} />
      ) : null}
    </AbsoluteFill>
  );
};

export const LearningHubFeatures: React.FC = () => (
  <AbsoluteFill style={{ background: theme.navy }}>
    {TIMED.map((beat) => (
      <Sequence
        key={beat.id}
        name={`${beat.id} (${beat.from}s–${beat.to}s)`}
        from={beat.startFrame - beat.pad}
        durationInFrames={beat.lengthFrames + beat.pad}
      >
        <BeatView beat={beat} />
      </Sequence>
    ))}
    {/* Vignette — a single static element, so it adds no motion during the hold. */}
    <AbsoluteFill
      style={{
        pointerEvents: 'none',
        background:
          'radial-gradient(ellipse at 50% 46%, rgba(0,0,0,0) 52%, rgba(0,0,0,0.30) 100%)',
      }}
    />
  </AbsoluteFill>
);

export const TOTAL_FRAMES = DURATION_FRAMES;
