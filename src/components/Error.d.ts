import {type Props as SVGIconProps} from '#/components/icons/common'

export function make(props: {
  icon?: React.ComponentType<SVGIconProps>
  title?: string
  message?: string
  onRetry?: () => unknown
  onGoBack?: () => unknown
  hideBackButton?: boolean
  isRetrying?: boolean
  secondaryAction?: {
    label: string
    accessibilityLabel?: string
    onPress: () => unknown
  }
}): React.JSX.Element
