import { Config } from '@remotion/cli/config';

Config.setVideoImageFormat('jpeg');
Config.setOverwriteOutput(true);
Config.setChromiumDisableWebSecurity(false);

// Deterministic output: no randomness anywhere in the composition, and a fixed
// concurrency so repeated renders produce identical frames.
Config.setConcurrency(2);
Config.setCodec('h264');
Config.setCrf(18);
