import {type PropsWithChildren} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type DialogControlProps} from '#/components/Dialog'
import {
  type AuxiliaryViewProps,
  type ItemIconProps,
  type ItemProps,
  type ItemTextProps,
  type TriggerProps,
} from './ContextMenu/types'

export type ContextMenuControlProps = DialogControlProps
export function useContextMenuControl(): DialogControlProps
export function Provider(props: PropsWithChildren): React.ReactNode
export function Root(props: PropsWithChildren): React.ReactNode
export function Trigger(props: TriggerProps): React.ReactNode
export function AuxiliaryView(props: AuxiliaryViewProps): React.ReactNode
export function Outer(
  props: PropsWithChildren<{
    label?: string
    align?: 'left' | 'right'
    style?: StyleProp<ViewStyle>
    onCloseAutoFocus?: (event: Event) => void
  }>,
): React.ReactNode
export function Item(props: ItemProps): React.ReactNode
export function ItemText(props: ItemTextProps): React.ReactNode
export function ItemIcon(props: ItemIconProps): React.ReactNode
export function ItemRadio(props: {selected: boolean}): React.ReactNode
export function LabelText(props: PropsWithChildren): React.ReactNode
export function Divider(): React.ReactNode
