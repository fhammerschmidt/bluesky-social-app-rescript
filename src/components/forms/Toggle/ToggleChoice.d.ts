import {type PropsWithChildren, type ReactElement} from 'react'
import {type ViewStyle} from 'react-native'

import {type TextStyleProp, type useTheme} from '#/alf'
import {type ItemState} from './ToggleItem'

export function LabelText(props: PropsWithChildren<TextStyleProp>): ReactElement
export function createSharedToggleStyles(props: {
  theme: ReturnType<typeof useTheme>
  selected: boolean
  hovered: boolean
  focused: boolean
  disabled: boolean
  isInvalid: boolean
}): {
  baseStyles: ViewStyle[]
  baseHoverStyles: ViewStyle[]
  indicatorStyles: ViewStyle[]
}
export function Checkbox(): ReactElement
export function BaseRadio(
  props: Pick<
    ItemState,
    'hovered' | 'focused' | 'selected' | 'disabled' | 'isInvalid'
  >,
): ReactElement
export function Radio(): ReactElement
export function RadioWithLabel(props: {
  label: string
  selected: boolean
}): ReactElement
