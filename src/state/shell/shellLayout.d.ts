import {type ComponentType, type PropsWithChildren} from 'react'
import {type LayoutChangeEvent} from 'react-native'
import {type SharedValue} from 'react-native-reanimated'
export const Provider: ComponentType<PropsWithChildren<{}>>
export function useShellLayout(): {
  headerHeight: SharedValue<number>
  footerHeight: SharedValue<number>
}
export function useShellHeaderLayout(): {
  height: SharedValue<number>
  onLayout: (event: LayoutChangeEvent) => void
}
