import {type AccessibilityProps} from 'react-native'

import type * as Toggle from '#/components/forms/Toggle'

type ItemProps = Omit<Toggle.ItemProps, 'style' | 'role' | 'children'> &
  AccessibilityProps & {
    children: React.ReactElement
    testID?: string
  }

export type GroupProps = Omit<Toggle.GroupProps, 'style' | 'type'> & {
  multiple?: boolean
}
export function Group(props: GroupProps): React.ReactElement
export function Button(props: ItemProps): React.ReactElement
export function ButtonText(props: {
  children: React.ReactNode
}): React.ReactElement
