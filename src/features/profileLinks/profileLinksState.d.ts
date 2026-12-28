import {type BlobRef, type l} from '@atproto/lex'
import {type DidString} from '@atproto/syntax'
import {type UseQueryResult} from '@tanstack/react-query'

import {type StructuredQueryKey} from '#/state/queries/util'
import {type app} from '#/lexicons'
import {type ProfileLink} from './profileLinkTypes'
export type StrongRef = {uri: l.AtUriString; cid: l.CidString}
export function useProfileViewLinks(
  profile: app.bsky.actor.defs.ProfileViewDetailed,
): ProfileLink[]
export function useCanEditProfileLinks(): boolean
export function ownProfileLinksQueryKey(
  did: string,
): StructuredQueryKey<{did: string}>
export function useWriteProfileLinks(): (
  did: DidString,
  links: ProfileLink[],
  existing: ProfileLink[],
) => Promise<{refs: StrongRef[]; deleteRemoved: () => Promise<void>}>
export function useSetOwnProfileLinksCache(): (
  did: string,
  links: ProfileLink[],
  refs: StrongRef[],
) => void

export function useOwnProfileLinksQuery(
  did: DidString,
  options?: {enabled?: boolean},
): UseQueryResult<ProfileLink[], Error>
export function useUploadLinkIcon(): (
  url: string,
) => Promise<{icon: BlobRef; previewUrl: string} | undefined>
