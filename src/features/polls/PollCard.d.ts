import {type ReactElement} from 'react'

import {type PollView} from './types'

export function PollCard(props: {
  poll: PollView
  isVotePending?: boolean
  onVote?: (option: number) => void
  onClosePoll?: () => void
}): ReactElement
