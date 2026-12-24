import {type ReactElement} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import {type PollEnd} from './pollState'

export function formatPollDuration(duration: number): string
export function PollDurationDialog(props: {
  control: DialogControlProps
  end: PollEnd
  onChangeEnd: (end: PollEnd) => void
}): ReactElement
