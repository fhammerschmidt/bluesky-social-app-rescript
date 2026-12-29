import {type TextProps} from 'react-native'

import {type TypographyVariant} from '#/lib/ThemeContext'
export type CustomTextProps = TextProps & {
  type?: TypographyVariant
  lineHeight?: number
  title?: string
  dataSet?: Record<string, string | number>
  selectable?: boolean
  /**
   * @deprecated No-op, see `emoji` in `#/alf/typographyStyles`.
   */
  emoji?: boolean
}

export function Text(
  props: React.PropsWithChildren<CustomTextProps>,
): React.ReactElement
export const make: typeof Text
