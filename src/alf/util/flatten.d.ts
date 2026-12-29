import {type DimensionValue, type StyleProp} from 'react-native'

export function flatten<T>(style?: StyleProp<T>): T extends (infer U)[] ? U : T
export function flattenToCSS(style: unknown): React.CSSProperties
interface PaddingStyle {
  padding?: DimensionValue
  paddingHorizontal?: DimensionValue
  paddingVertical?: DimensionValue
  paddingTop?: DimensionValue
  paddingBottom?: DimensionValue
  paddingLeft?: DimensionValue
  paddingRight?: DimensionValue
}
export function extractPadding(style?: StyleProp<PaddingStyle>): {
  paddingTop: number
  paddingBottom: number
  paddingLeft: number
  paddingRight: number
}
