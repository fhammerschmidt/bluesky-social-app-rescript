import {type PressableProps, type StyleProp, type TextStyle} from 'react-native'

import {type Props as IconProps} from '#/components/icons/common'

type Props = {
  icon: React.ComponentType<IconProps>
  iconStyle?: StyleProp<TextStyle>
  label: string
  onPress?: PressableProps['onPress']
  testID?: string
} & Omit<
  PressableProps,
  | 'onPress'
  | 'style'
  | 'testID'
  | 'accessibilityRole'
  | 'accessibilityLabel'
  | 'accessibilityHint'
>
export function CircleChromeButton(props: Props): React.JSX.Element
export const make: typeof CircleChromeButton
