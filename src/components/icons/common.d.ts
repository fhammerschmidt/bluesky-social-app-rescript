import {type JSX} from 'react'
import {type TextProps} from 'react-native'
import {type PathProps, type SvgProps} from 'react-native-svg'

import {type tokens} from '#/alf'

export declare const sizes: {
  readonly '2xs': 8
  readonly xs: 12
  readonly sm: 16
  readonly md: 20
  readonly lg: 24
  readonly xl: 28
  readonly '2xl': 32
  readonly '3xl': 48
  readonly '4xl': 64
}

export type Props = {
  fill?: PathProps['fill']
  style?: TextProps['style']
  size?: keyof typeof sizes
  gradient?: keyof typeof tokens.gradients
} & Omit<SvgProps, 'style' | 'size'>

export declare function useCommonSVGProps(
  props: Props,
  defaultViewBox?: string,
): Omit<
  Props,
  'fill' | 'size' | 'gradient' | 'viewBox' | 'width' | 'height' | 'style'
> & {
  fill: NonNullable<Props['fill']>
  width: number
  height: number
  viewBox: string
  style: TextProps['style']
  gradient: JSX.Element | null
}
