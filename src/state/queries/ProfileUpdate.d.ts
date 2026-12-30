import {type Un$Typed} from '@atproto/lex'
import {type UseMutationResult} from '@tanstack/react-query'

import {type ImageMeta} from '#/state/ComposerImageState'
import {type app} from '#/lexicons'

interface ProfileUpdateParams {
  profile: app.bsky.actor.defs.ProfileViewDetailed
  updates:
    | Un$Typed<app.bsky.actor.profile.Main>
    | ((
        existing: Un$Typed<app.bsky.actor.profile.Main>,
      ) => Un$Typed<app.bsky.actor.profile.Main>)
  newUserAvatar?: ImageMeta | undefined | null
  newUserBanner?: ImageMeta | undefined | null
  checkCommitted?: (
    profile: app.bsky.actor.getProfile.$OutputBody | undefined,
    err: unknown,
  ) => boolean
}
export function useProfileUpdateMutation(): UseMutationResult<
  void,
  Error,
  ProfileUpdateParams
>
