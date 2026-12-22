// Temporary TypeScript boundary until the remaining callers move to ReScript.
import type {AtUriString} from '@atproto/syntax'

export const maxActivityListUris: 150
export function makeActivityListLink(uris: string[]): string
export function parseActivityListUris(uris: string): AtUriString[]
