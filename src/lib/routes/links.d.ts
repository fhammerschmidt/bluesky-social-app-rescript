import {type app} from '#/lexicons'

export function makeProfileLink(
  info: {did: string; handle: string},
  ...segments: string[]
): string
export function makeCustomFeedLink(
  did: string,
  rkey: string,
  segment?: string,
  feedCacheKey?: 'discover' | 'explore',
): string
export function makeListLink(
  did: string,
  rkey: string,
  ...segments: string[]
): string
export function makeTagLink(did: string): string
export function makeTopicLink(value: string): string
export function makeSearchLink(props: {query: string; from?: string}): string
export function makeStarterPackLink(
  starterPackOrName:
    | app.bsky.graph.defs.StarterPackViewBasic
    | app.bsky.graph.defs.StarterPackView
    | string,
  rkey?: string,
): string
