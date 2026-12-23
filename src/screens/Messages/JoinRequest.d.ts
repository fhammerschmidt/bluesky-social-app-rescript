import {type ReactNode} from 'react'

import {type LoggedOutScreenState} from '#/view/com/auth/LoggedOut'

export function JoinRequest(props: {
  setScreenState: (state: LoggedOutScreenState) => void
}): ReactNode
