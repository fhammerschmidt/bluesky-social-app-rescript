import {
  type StyleProp,
  type TextProps as RNTextProps,
  type TextStyle,
} from 'react-native'

import {type Alf, type MutableTextStyle} from '#/alf'

export function normalizeTextStyles(
  styles: StyleProp<TextStyle>,
  opts: {fontScale: number; fontFamily: Alf['fonts']['family']} & Pick<
    Alf,
    'flags'
  >,
): MutableTextStyle
export type TextProps = RNTextProps & {
  selectable?: boolean
  dataSet?: Record<string, string | number | undefined>
  title?: string
  /** @deprecated No-op. */
  emoji?: boolean
}
export function isOnlyEmoji(text: string): boolean
