import {type AnalyticsContextType} from '#/analytics'
import {type app} from '#/lexicons'
import {type DraftSummary, type GifDisplay} from './schema'

export function parseGifFromUrl(uri: string): GifDisplay | undefined
export function draftViewToSummary(args: {
  view: app.bsky.draft.defs.DraftView
  analytics: AnalyticsContextType
}): DraftSummary
export function threadgateToUISettings(
  rules?: app.bsky.draft.defs.Draft['threadgateAllow'],
): Array<{type: string; list?: string}>
export function extractLocalRefs(draft: app.bsky.draft.defs.Draft): Set<string>
