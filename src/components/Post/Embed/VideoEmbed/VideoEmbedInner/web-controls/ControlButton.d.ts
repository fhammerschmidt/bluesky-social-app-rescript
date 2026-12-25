import {type ComponentType} from 'react'
import {type SvgProps} from 'react-native-svg'

export type Props = {
  active: boolean
  activeLabel: string
  inactiveLabel: string
  activeIcon: ComponentType<Pick<SvgProps, 'fill' | 'width'>>
  inactiveIcon: ComponentType<Pick<SvgProps, 'fill' | 'width'>>
  onPress: () => void
}
export const ControlButton: ComponentType<Props>
export const make: typeof ControlButton
