import {type Client} from '@atproto/lex'

import {type app} from '#/lexicons'

type Request = {pdsClient: Client; postUri: string}
export function getPostgateRecord(
  input: Request,
): Promise<app.bsky.feed.postgate.Main | undefined>
export function writePostgateRecord(
  input: Request & {postgate: app.bsky.feed.postgate.Main},
): Promise<void>
export function upsertPostgate(
  input: Request,
  callback: (
    postgate: app.bsky.feed.postgate.Main | undefined,
  ) => Promise<app.bsky.feed.postgate.Main | undefined>,
): Promise<void>
