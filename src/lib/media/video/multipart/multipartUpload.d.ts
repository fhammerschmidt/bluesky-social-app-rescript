import {type Client} from '@atproto/lex'

import {type CompressedVideo} from '#/lib/media/video/types'
import {type app} from '#/lexicons'
export function uploadVideoMultipart(options: {
  video: CompressedVideo
  client: Client
  dispatchUrl: string | URL
  setProgress: (progress: number) => void
  signal: AbortSignal
}): Promise<app.bsky.video.defs.JobStatus>
