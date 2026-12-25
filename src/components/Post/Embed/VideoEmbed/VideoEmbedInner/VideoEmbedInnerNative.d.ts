import {type ComponentType, type Ref} from 'react'

import {type VideoWatchMode} from '#/lib/media/video/videoFeedFeedback'
import {type app} from '#/lexicons'

export type Props = {
  ref: Ref<{togglePlayback: () => void}>
  embed: app.bsky.embed.video.View
  setStatus: (status: 'playing' | 'paused') => void
  setIsLoading: (isLoading: boolean) => void
  setIsActive: (isActive: boolean) => void
  onPlaybackStart: (autoplay: boolean) => void
  onPlaybackProgress: (
    progressSeconds: number,
    durationSeconds: number | undefined,
  ) => void
  onPlaybackModeChange?: (mode: Partial<VideoWatchMode>) => void
  onError?: (error: string) => void
}
export const VideoEmbedInnerNative: ComponentType<Props>
export const make: typeof VideoEmbedInnerNative
