import {type StyleProp, type TextStyle, type ViewStyle} from 'react-native'

import {type ButtonIcon, type ButtonProps} from '#/components/Button'
import {type Props as SVGIconProps} from '#/components/icons/common'

export type EmptyStateButtonProps = Omit<ButtonProps, 'children' | 'label'> & {
  label: string
  text: string
  icon?: React.ComponentProps<typeof ButtonIcon>['icon']
}

export function EmptyState(props: {
  testID?: string
  icon?: React.ComponentType<SVGIconProps> | React.ReactElement | null
  iconSize?: 'xs' | 'sm' | 'md' | 'lg' | 'xl' | '2xl' | '3xl' | '4xl'
  iconColor?: string
  message: string
  style?: StyleProp<ViewStyle>
  textStyle?: StyleProp<TextStyle>
  button?: EmptyStateButtonProps
}): React.JSX.Element
