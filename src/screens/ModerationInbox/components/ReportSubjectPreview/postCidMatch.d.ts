import {type app} from '#/lexicons'
export function postCidMatch(
  post: Pick<app.bsky.feed.defs.PostView, 'cid' | 'record'>,
  subjectCid: string,
): 'record' | 'embed' | undefined
export function isEditedSinceReport(
  post: Pick<app.bsky.feed.defs.PostView, 'cid' | 'editedAt'>,
  subjectCid: string,
  reportRecord: unknown,
): boolean
