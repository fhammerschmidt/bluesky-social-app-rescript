import {type ImagePickerAsset} from 'expo-image-picker'

import {type VideoTelemetry} from '#/lib/media/video/videoTelemetry'
import {type VideoAction, type VideoState} from './video'

export const NO_VIDEO: Readonly<{
  status: 'idle'
  progress: 0
  abortController: AbortController
  asset: undefined
  video: undefined
  jobId: undefined
  pendingPublish: undefined
  telemetry: undefined
  altText: ''
  captions: never[]
}>
export function createVideoState(
  asset: ImagePickerAsset,
  abortController: AbortController,
  telemetry: VideoTelemetry,
): Extract<VideoState, {status: 'compressing'}>
export function videoReducer(state: VideoState, action: VideoAction): VideoState
