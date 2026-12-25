import {type ComponentType} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'

import {type ButtonSize} from '#/components/Button'
import {type com} from '#/lexicons'
export const LabelsOnMe: ComponentType<{
  labels: com.atproto.label.defs.Label[] | undefined
  size?: ButtonSize
  style?: StyleProp<ViewStyle>
}>
export const make: typeof LabelsOnMe
