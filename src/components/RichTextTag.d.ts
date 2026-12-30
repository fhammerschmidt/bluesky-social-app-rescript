import {type StyleProp, type TextStyle} from 'react-native'
export function RichTextTag(props: {
  tag: string
  display: string
  authorHandle?: string
  textStyle: StyleProp<TextStyle>
}): React.ReactNode
export const make: typeof RichTextTag
