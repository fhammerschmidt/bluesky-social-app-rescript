import {type ReactNode} from 'react'
import {
  type AccessibilityActionEvent,
  type AccessibilityProps,
} from 'react-native'

import {type GroupNotificationView} from '#/state/queries/notifications/grouped/groupActors'
import {type app} from '#/lexicons'
type ProfileView = app.bsky.actor.defs.ProfileViewBasic
export function useGroupNames(notification: GroupNotificationView): {
  actor: ProfileView
  name: string
  second: ProfileView | undefined
  secondName: string | undefined
  others: number
}
export function GroupRoot(props: {
  notification: GroupNotificationView
  href: string
  label: string
  toggleOnPress?: boolean
  accessibilityActions?: AccessibilityProps['accessibilityActions']
  onAccessibilityAction?: (event: AccessibilityActionEvent) => void
  onBeforePress?: () => void
  testID?: string
  children: ReactNode
}): ReactNode
export function AvatarRow(props: {actor?: ProfileView}): ReactNode
