import {type GestureResponderEvent} from 'react-native'
import {type BottomSheetViewProps} from '@bsky.app/bottom-sheet'

import {type TextStyleProp} from '#/alf'
import {type ButtonColor} from '#/components/Button'
import type * as Dialog from '#/components/Dialog'
import {type Props as SVGIconProps} from '#/components/icons/common'
export {
  type DialogControlProps as PromptControlProps,
  useDialogControl as usePromptControl,
} from '#/components/Dialog'
export function Outer(
  props: React.PropsWithChildren<{
    control: Dialog.DialogControlProps
    testID?: string
    nativeOptions?: Omit<BottomSheetViewProps, 'children'>
    webOptions?: {onBackgroundPress?: (e: GestureResponderEvent) => void}
    onClose?: () => void
  }>,
): React.ReactNode
export function TitleText(
  props: React.PropsWithChildren<TextStyleProp>,
): React.ReactNode
export function DescriptionText(
  props: React.PropsWithChildren<{selectable?: boolean} & TextStyleProp>,
): React.ReactNode
export function Actions(props: {children: React.ReactNode}): React.ReactNode
export function Content(props: {children: React.ReactNode}): React.ReactNode
export function Cancel(props: {cta?: string}): React.ReactNode
export function Action(props: {
  onPress: (e: GestureResponderEvent) => void
  color?: ButtonColor
  cta?: string
  disabled?: boolean
  icon?: React.ComponentType<SVGIconProps>
  shouldCloseOnPress?: boolean
  testID?: string
}): React.ReactNode
export function Basic(
  props: React.PropsWithChildren<{
    control: Dialog.DialogOuterProps['control']
    title: string
    description?: string
    cancelButtonCta?: string
    confirmButtonCta?: string
    onConfirm: (e: GestureResponderEvent) => void
    onClose?: () => void
    confirmButtonColor?: ButtonColor
    showCancel?: boolean
  }>,
): React.ReactNode
