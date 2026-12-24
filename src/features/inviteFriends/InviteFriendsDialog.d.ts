import {type ReactElement} from 'react'

import {type DialogControlProps} from '#/components/Dialog'

export function InviteFriendsDialog(props: {
  control: DialogControlProps
  onClose?: () => void
}): ReactElement | null
