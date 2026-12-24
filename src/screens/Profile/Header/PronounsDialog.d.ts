import {type ReactElement} from 'react'
import {type MessageDescriptor} from '@lingui/core'

import {type DialogControlProps} from '#/components/Dialog'

export const PRONOUN_SUGGESTIONS: MessageDescriptor[]
export function PronounsDialog(props: {
  control: DialogControlProps
  pronouns: string
  onSave: (pronouns: string) => void
}): ReactElement
