import {type ComponentType, type ReactNode} from 'react'
import {type toast as sonner} from 'sonner-native'

import {
  type ButtonProps,
  type UninheritableButtonProps,
} from '#/components/Button'
import {type Props as SVGIconProps} from '#/components/icons/common'

export type ToastType = 'default' | 'success' | 'error' | 'warning' | 'info'
export type ExternalToast = Exclude<
  Parameters<typeof sonner.custom>[1],
  undefined
>
export type BaseToastOptions = Pick<
  ExternalToast,
  'duration' | 'dismissible' | 'promiseOptions'
> & {
  type?: ToastType
  onDismiss?: () => void
  onPress?: () => void
  onAutoClose?: () => void
}

export const DURATION: number
export const api: typeof sonner
export function ToastOutlet(): ReactNode
export function Outer(props: {children: ReactNode}): ReactNode
export function Text(props: {children: ReactNode}): ReactNode
export function Icon(props: {icon?: ComponentType<SVGIconProps>}): ReactNode
export function ToastConfigProvider(props: {
  id: string
  type: ToastType
  children: ReactNode
}): ReactNode
export function Action(
  props: Omit<ButtonProps, UninheritableButtonProps | 'children'> & {
    children: ReactNode
  },
): ReactNode
export function show(content: ReactNode, options?: BaseToastOptions): void
