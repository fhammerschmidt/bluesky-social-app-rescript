import {type ReactNode} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type TriggerChildProps} from '#/components/Menu/types'

export function StatusBadge(props: {
  label: string
  style?: StyleProp<ViewStyle>
  pressableProps?: TriggerChildProps['props']
}): ReactNode
