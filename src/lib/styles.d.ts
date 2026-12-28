import {type StyleProp, type TextStyle} from 'react-native'

import {type Theme, type TypographyVariant} from './ThemeContext'
/** @deprecated use ALF colors instead */
export const colors: Record<
  | 'white'
  | 'black'
  | 'gray1'
  | 'gray2'
  | 'gray3'
  | 'gray4'
  | 'gray5'
  | 'gray6'
  | 'gray7'
  | 'gray8'
  | 'blue0'
  | 'blue1'
  | 'blue2'
  | 'blue3'
  | 'blue4'
  | 'blue5'
  | 'blue6'
  | 'blue7'
  | 'red1'
  | 'red2'
  | 'red3'
  | 'red4'
  | 'red5'
  | 'red6'
  | 'red7'
  | 'pink1'
  | 'pink2'
  | 'pink3'
  | 'pink4'
  | 'pink5'
  | 'purple1'
  | 'purple2'
  | 'purple3'
  | 'purple4'
  | 'purple5'
  | 'green1'
  | 'green2'
  | 'green3'
  | 'green4'
  | 'green5',
  string
>
/** @deprecated use ALF atoms instead */
export const s: {
  footerSpacer: {height: number}
  contentContainer: {paddingBottom: number}
  mr2: {marginRight: number}
  mr5: {marginRight: number}
  mr10: {marginRight: number}
  mr20: {marginRight: number}
  ml2: {marginLeft: number}
  ml5: {marginLeft: number}
  ml10: {marginLeft: number}
  ml20: {marginLeft: number}
  mt2: {marginTop: number}
  mt5: {marginTop: number}
  mt10: {marginTop: number}
  mt20: {marginTop: number}
  mb2: {marginBottom: number}
  mb5: {marginBottom: number}
  mb10: {marginBottom: number}
  mb20: {marginBottom: number}
  p2: {padding: number}
  p5: {padding: number}
  p10: {padding: number}
  p20: {padding: number}
  pr2: {paddingRight: number}
  pr5: {paddingRight: number}
  pr10: {paddingRight: number}
  pr20: {paddingRight: number}
  pl2: {paddingLeft: number}
  pl5: {paddingLeft: number}
  pl10: {paddingLeft: number}
  pl20: {paddingLeft: number}
  pt2: {paddingTop: number}
  pt5: {paddingTop: number}
  pt10: {paddingTop: number}
  pt20: {paddingTop: number}
  pb2: {paddingBottom: number}
  pb5: {paddingBottom: number}
  pb10: {paddingBottom: number}
  pb20: {paddingBottom: number}
  px5: {paddingHorizontal: number}
  hContentRegion: {minHeight?: '100%'; height?: '100%'}
  textCenter: {textAlign: 'center'}
  white: {color: string}
  black: {color: string}
}
export function lh(
  theme: Theme,
  type: TypographyVariant,
  height: number,
): TextStyle
export function addStyle<T>(
  base: StyleProp<T>,
  addedStyle: StyleProp<T>,
): StyleProp<T>
