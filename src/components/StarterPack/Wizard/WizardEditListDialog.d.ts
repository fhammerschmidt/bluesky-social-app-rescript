import {type ReactNode} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {
  type WizardAction,
  type WizardState,
} from '#/screens/StarterPack/Wizard/StarterPackWizardState'
import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
export function WizardEditListDialog(props: {
  control: DialogControlProps
  state: WizardState
  dispatch: (action: WizardAction) => void
  moderationOpts: ModerationOpts
  profile: app.bsky.actor.defs.ProfileViewDetailed
}): ReactNode
