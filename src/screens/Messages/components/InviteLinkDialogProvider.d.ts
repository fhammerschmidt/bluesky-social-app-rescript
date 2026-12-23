import {type ReactNode} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import {type ConvoWithDetails} from '#/components/dms/util'

export function useInviteLinkDialog(): DialogControlProps | null
export function InviteLinkDialogProvider(props: {
  convo: ConvoWithDetails | undefined
  children: ReactNode
}): ReactNode
