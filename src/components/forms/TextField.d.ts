import type {
  AccessibilityProps,
  TextInput,
  TextInputProps,
  ViewStyle,
} from 'react-native'
import type {
  ComponentType,
  PropsWithChildren,
  ReactElement,
  RefObject,
} from 'react'

import type {Props as SVGIconProps} from '#/components/icons/common'
import type {TextStyleProp} from '#/alf'

export type RootProps = PropsWithChildren<{isInvalid?: boolean} & TextStyleProp>
export type InputProps = Omit<
  TextInputProps,
  'value' | 'onChangeText' | 'placeholder'
> & {
  label: string
  value?: string
  onChangeText?: (value: string) => void
  isInvalid?: boolean
  inputRef?:
    | React.RefObject<React.ComponentRef<typeof TextInput> | null>
    | React.ForwardedRef<React.ComponentRef<typeof TextInput>>
  /**
   * Note: this currently falls back to the label if not specified. However,
   * most new designs have no placeholder. We should eventually remove this fallback
   * behaviour, but for now just pass `null` if you want no placeholder -sfn
   */
  placeholder?: string | null | undefined
}

export function Root(props: RootProps): ReactElement
export function useTextFieldContext(): {
  inputRef: RefObject<React.ComponentRef<typeof TextInput> | null> | null
  isInvalid: boolean
  hovered: boolean
  onHoverIn: () => void
  onHoverOut: () => void
  focused: boolean
  onFocus: () => void
  onBlur: () => void
}
export function useSharedInputStyles(): {
  chromeHover: ViewStyle
  chromeFocus: ViewStyle
  chromeError: ViewStyle
  chromeErrorHover: ViewStyle
}
export function createInput(
  Component: typeof TextInput,
): ComponentType<InputProps>
export const Input: ComponentType<InputProps>
export function LabelText(
  props: PropsWithChildren<{nativeID?: string}>,
): ReactElement
export function Icon(props: {icon: ComponentType<SVGIconProps>}): ReactElement
export function SuffixText(
  props: PropsWithChildren<
    TextStyleProp & {
      label: string
      accessibilityHint?: AccessibilityProps['accessibilityHint']
    }
  >,
): ReactElement
export function GhostText(props: {
  children: string
  value: string
}): ReactElement
