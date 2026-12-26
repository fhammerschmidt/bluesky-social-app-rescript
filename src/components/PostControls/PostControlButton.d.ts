import {type Insets, type View} from 'react-native'

import {type ButtonProps} from '#/components/Button'
import {type Props as SVGIconProps} from '#/components/icons/common'
import {type TextProps} from '#/components/Typography'

export declare const DEFAULT_HITSLOP: {
  top: number
  bottom: number
  left: number
  right: number
}
export declare function PostControlButton(
  props: Omit<ButtonProps, 'hitSlop'> & {
    ref?: React.Ref<React.ComponentRef<typeof View>>
    active?: boolean
    big?: boolean
    color?: string
    activeColor?: string
    hitSlop?: Insets
  },
): React.ReactElement
export declare function PostControlButtonIcon(
  props: SVGIconProps & {icon: React.ComponentType<SVGIconProps>},
): React.ReactElement
export declare function PostControlButtonText(
  props: TextProps,
): React.ReactElement
export declare const make: typeof PostControlButton
