import {type PropsWithChildren, type ReactElement} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
export function AccordionAnimation(
  props: PropsWithChildren<{
    isExpanded: boolean
    duration?: number
    style?: StyleProp<ViewStyle>
  }>,
): ReactElement
