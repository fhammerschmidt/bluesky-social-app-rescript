import {type moderateProfile} from '@bsky/sdk/moderation'

import {type useModerationOpts} from '#/state/preferences/ModerationOptions'
import {type useProfileQuery} from '#/state/queries/profile'
type Query = ReturnType<typeof useProfileQuery>
export function useSubjectPreviewProfile(did?: string): {
  query: Query
  profile: Query['data']
  opts: ReturnType<typeof useModerationOpts>
  moderation: ReturnType<typeof moderateProfile> | undefined
  name: string
  handle: string | undefined
}
