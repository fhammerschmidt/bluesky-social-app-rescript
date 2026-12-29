import {type DialogControlProps} from '#/components/Dialog'
import type * as bsky from '#/types/bsky'

export function VerificationCreatePrompt(props: {
  control: DialogControlProps
  profile: bsky.profile.AnyProfileView
}): React.ReactNode
