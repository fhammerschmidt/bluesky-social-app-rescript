import {type StyleProp, type TextStyle, type ViewStyle} from 'react-native'

import {type DialogControlProps} from '#/components/Dialog'
import {
  type ContextType,
  type GroupProps,
  type ItemIconProps,
  type ItemProps,
  type ItemTextProps,
  type OuterProps,
  type TriggerProps,
} from '#/components/Menu/types'

export type MenuControlProps = DialogControlProps
export function useMenuControl(): MenuControlProps
export function useMenuContext(): ContextType
export function Root(
  props: React.PropsWithChildren<{
    control?: MenuControlProps
  }>,
): React.JSX.Element
export function Trigger(props: TriggerProps): React.ReactNode
export function Outer(props: OuterProps): React.JSX.Element
export function Item(props: ItemProps): React.JSX.Element
export function ItemText(props: ItemTextProps): React.JSX.Element
export function ItemIcon(props: ItemIconProps): React.JSX.Element
export function ItemRadio(props: {selected: boolean}): React.JSX.Element
export function ContainerItem(props: {
  children: React.ReactNode
  style?: StyleProp<ViewStyle>
}): React.JSX.Element | null
export function LabelText(props: {
  children: React.ReactNode
  style?: StyleProp<TextStyle>
}): React.JSX.Element
export function Group(props: GroupProps): React.ReactNode
export function Divider(): React.JSX.Element | null
