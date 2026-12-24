import {type Client} from '@atproto/lex'
import {type I18n} from '@lingui/core'

import {type CompressedVideo} from '#/lib/media/video/types'
import {type app} from '#/lexicons'
export function uploadVideo(options: {
  video: CompressedVideo
  client: Client
  dispatchUrl: string | URL
  setProgress: (progress: number) => void
  signal: AbortSignal
  i18n: I18n
}): Promise<app.bsky.video.defs.JobStatus>
