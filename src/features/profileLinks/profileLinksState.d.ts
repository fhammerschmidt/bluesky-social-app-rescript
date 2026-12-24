import {type l} from '@atproto/lex'
import {type DidString} from '@atproto/syntax'

import {type StructuredQueryKey} from '#/state/queries/util'
import {type usePdsClient} from '#/state/session'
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
export function useWriteProfileLinksCore(
  deleteRemovedFor: (
    client: ReturnType<typeof usePdsClient>,
    did: DidString,
    removed: ProfileLink[],
  ) => () => Promise<void>,
): (
  did: DidString,
  links: ProfileLink[],
  existing: ProfileLink[],
) => Promise<{refs: StrongRef[]; deleteRemoved: () => Promise<void>}>
export function useSetOwnProfileLinksCache(): (
  did: string,
  links: ProfileLink[],
  refs: StrongRef[],
) => void
