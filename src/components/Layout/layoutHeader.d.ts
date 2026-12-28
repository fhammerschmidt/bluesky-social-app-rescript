import {type ComponentRef, type ReactNode, type RefObject} from 'react'
import {type View} from 'react-native'

import {type TextStyleProp} from '#/alf'
import {type ButtonProps} from '#/components/Button'

export function Outer(props: {
  children: ReactNode
  noBottomBorder?: boolean
  headerRef?: RefObject<ComponentRef<typeof View> | null>
  sticky?: boolean
}): ReactNode
export function Content(props: {
  children?: ReactNode
  align?: 'platform' | 'left'
}): ReactNode
export function Slot(props: {children?: ReactNode}): ReactNode
export function BackButton(props: Partial<ButtonProps>): ReactNode
export function MenuButton(): ReactNode
export function TitleText(
  props: {children: ReactNode} & TextStyleProp,
): ReactNode
export function SubtitleText(props: {children: ReactNode}): ReactNode
