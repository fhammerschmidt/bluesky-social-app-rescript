// Temporary TypeScript boundary until the remaining callers move to ReScript.
import type {AtUriString} from '@atproto/syntax'

import type * as bsky from '#/types/bsky'

export function createStarterPackLinkFromAndroidReferrer(
  referrerQueryString: string,
): string | null
export function parseStarterPackUri(
  uri?: string,
): {name: string; rkey: string} | null
export function createStarterPackGooglePlayUri(
  name: string,
  rkey: string,
): string | null
export function httpStarterPackUriToAtUri(httpUri?: string): string | null
export function getStarterPackOgCard(
  didOrStarterPack: bsky.starterPack.AnyStarterPackView | string,
  rkey?: string,
): string
export function createStarterPackUri(args: {
  did: string
  rkey: string
}): AtUriString
export function startUriToStarterPackUri(uri: string): string
