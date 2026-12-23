import {type VideoCompressSkipReason} from '#/lib/media/video/types'

export type VideoProgressPhase =
  'compressing' | 'uploading' | 'uploadingWithoutCompression' | 'processing'
export function didSkipVideoCompression(
  reason: VideoCompressSkipReason | undefined,
): boolean
export function videoProgressForPhase(
  phase: VideoProgressPhase,
  phaseProgress: number,
): number
export function videoProgressWithinPhase(
  phase: VideoProgressPhase,
  progress: number,
): number
export function advanceVideoProgress(
  currentProgress: number,
  phase: VideoProgressPhase,
  phaseProgress: number,
): number
