import {
  type AudioCodec,
  type Input as MediaBunnyInput,
  type VideoCodec,
} from 'mediabunny'

import {type ProbedMetadata} from './types'

export function probeWithMediaBunny(blob: Blob): Promise<ProbedMetadata>
export function findEncodableVideoCodec(
  width: number,
  height: number,
): Promise<{codec: VideoCodec; useWebM: boolean} | null>
export function findEncodableAudioCodec(
  audioTrack: Awaited<ReturnType<MediaBunnyInput['getPrimaryAudioTrack']>>,
  useWebM: boolean,
): Promise<{codec: AudioCodec} | null>
export function calculateDimensions(
  width: number,
  height: number,
  maxDimension: number,
): {width: number; height: number}
