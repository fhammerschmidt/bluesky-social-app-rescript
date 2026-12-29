import {type TextProps} from '#/alf/typographyStyles'

export type {TextProps}
export {Text as Span} from 'react-native'
export function Text(props: TextProps): React.JSX.Element
export const H1: typeof Text
export const H2: typeof Text
export const H3: typeof Text
export const H4: typeof Text
export const H5: typeof Text
export const H6: typeof Text
export function P(props: TextProps): React.JSX.Element
