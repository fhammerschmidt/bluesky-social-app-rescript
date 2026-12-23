import {type ReactNode} from 'react'

import {type DialogOuterProps} from '#/components/Dialog'

type ControlProps = {
  control: DialogOuterProps['control']
  onConfirm: () => void
}
export function EditNamePrompt(
  props: ControlProps & {value: string; onChangeText: (value: string) => void},
): ReactNode
export function LockChatPrompt(props: ControlProps): ReactNode
export function LeaveChatPrompt(
  props: ControlProps & {groupName: string},
): ReactNode
export function LeaveAndLockChatPrompt(
  props: ControlProps & {groupName: string},
): ReactNode
export function RemoveMemberPrompt(
  props: ControlProps & {displayName: string},
): ReactNode
