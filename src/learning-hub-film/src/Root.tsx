import React from 'react';
import { Composition } from 'remotion';
import { LearningHubFeatures } from './Video';
import { WIDTH, HEIGHT, FPS, DURATION_FRAMES } from './theme';

export const RemotionRoot: React.FC = () => (
  <Composition
    id="learning-hub-features"
    component={LearningHubFeatures}
    durationInFrames={DURATION_FRAMES}
    fps={FPS}
    width={WIDTH}
    height={HEIGHT}
  />
);
