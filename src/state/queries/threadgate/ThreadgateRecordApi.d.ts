import {type Client} from '@atproto/lex'

import {type app} from '#/lexicons'
import {type ThreadgateAllowUISetting} from './types'

export const MAX_HIDDEN_REPLIES: 300
export function getThreadgateRecord(options: {
  pdsClient: Client
  postUri: string
}): Promise<app.bsky.feed.threadgate.Main | null>
export function writeThreadgateRecord(options: {
  pdsClient: Client
  postUri: string
  threadgate: app.bsky.feed.threadgate.Main
}): Promise<void>
export function upsertThreadgate(
  options: {pdsClient: Client; postUri: string},
  callback: (
    threadgate: app.bsky.feed.threadgate.Main | null,
  ) => Promise<app.bsky.feed.threadgate.Main | undefined>,
): Promise<void>
export function updateThreadgateAllow(options: {
  pdsClient: Client
  postUri: string
  allow: ThreadgateAllowUISetting[]
}): Promise<void>
export function validateThreadgateRecordOrThrow(
  record: app.bsky.feed.threadgate.Main,
): void
