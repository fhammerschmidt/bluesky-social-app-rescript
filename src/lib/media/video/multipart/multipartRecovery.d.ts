import {type Client} from '@atproto/lex'

import {type app} from '#/lexicons'
import {type UploadStatusResponse} from './types'
export function throwIfAborted(signal: AbortSignal): void
export function getUploadStatusWithRetry(
  jobId: string,
  token: string,
  signal: AbortSignal,
): Promise<UploadStatusResponse>
export function abortThenRethrowOrResolve(
  jobId: string,
  token: string,
  cause: unknown,
): Promise<app.bsky.video.defs.JobStatus>
export function createTokenProvider(
  client: Client,
  dispatchUrl: string | URL,
  signal: AbortSignal,
): {get: (forceRefresh?: boolean) => Promise<string>}
