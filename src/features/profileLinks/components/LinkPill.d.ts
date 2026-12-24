import {type ReactElement} from 'react'
import {type AccessibilityActionEvent} from 'react-native'

import {type ProfileLink} from '../profileLinkTypes'
export type PillA11yActions = {
  accessibilityActions?: {name: string; label: string}[]
  onAccessibilityAction?: (event: AccessibilityActionEvent) => void
}
export function linkLabel(link: ProfileLink): string
export function ProfileLinkPill(props: {
  link: ProfileLink
  did?: string
  onPress?: () => void
  onLongPress?: () => void
  label?: string
  hint?: string
  arrow?: boolean
  handle?: boolean
  testID?: string
  a11yActions?: PillA11yActions
  opensLink?: boolean
}): ReactElement
