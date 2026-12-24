import {type ReactNode} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {
  type WizardAction,
  type WizardState,
} from '#/screens/StarterPack/Wizard/StarterPackWizardState'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

type Common = {
  btnType: 'checkbox' | 'remove'
  state: WizardState
  dispatch: (action: WizardAction) => void
  moderationOpts: ModerationOpts
}
export function WizardProfileCard(
  props: Common & {
    profile: bsky.profile.AnyProfileView
    subjectOptedOut?: boolean
  },
): ReactNode
export function WizardFeedCard(
  props: Common & {generator: app.bsky.feed.defs.GeneratorView},
): ReactNode
