import {
  type StyleProp,
  type TextProps,
  type TextStyle,
  type TouchableOpacity,
  type ViewStyle,
} from 'react-native'

import {type TypographyVariant} from '#/lib/ThemeContext'
interface Props extends React.ComponentProps<typeof TouchableOpacity> {
  testID?: string
  style?: StyleProp<ViewStyle>
  href?: string
  title?: string
  children?: React.ReactNode
  hoverStyle?: StyleProp<ViewStyle>
  noFeedback?: boolean
  asAnchor?: boolean
  dataSet?: Record<string, string | number | boolean | undefined>
  anchorNoUnderline?: boolean
  navigationAction?: 'push' | 'replace' | 'navigate'
  onPointerEnter?: () => void
  onPointerLeave?: () => void
  onBeforePress?: () => void
}

export const Link: React.NamedExoticComponent<Props>
export const make: typeof Link
export const TextLink: React.NamedExoticComponent<
  {
    testID?: string
    type?: TypographyVariant
    style?: StyleProp<TextStyle>
    href: string
    text: string | React.JSX.Element | React.ReactNode
    numberOfLines?: number
    lineHeight?: number
    dataSet?: Record<string, string | number | boolean | undefined>
    title?: string
    disableMismatchWarning?: boolean
    navigationAction?: 'push' | 'replace' | 'navigate'
    anchorNoUnderline?: boolean
    onBeforePress?: () => void
  } & TextProps
>
interface TextLinkOnWebOnlyProps extends TextProps {
  testID?: string
  type?: TypographyVariant
  style?: StyleProp<TextStyle>
  href: string
  text: string | React.JSX.Element
  numberOfLines?: number
  lineHeight?: number
  accessible?: boolean
  accessibilityLabel?: string
  accessibilityHint?: string
  title?: string
  navigationAction?: 'push' | 'replace' | 'navigate'
  disableMismatchWarning?: boolean
  onBeforePress?: () => void
  onPointerEnter?: () => void
  anchorNoUnderline?: boolean
}

export const TextLinkOnWebOnly: React.NamedExoticComponent<TextLinkOnWebOnlyProps>
