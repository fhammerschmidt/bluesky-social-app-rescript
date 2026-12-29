import {type ColorValue} from 'react-native'
export interface GestureAction {
  color: ColorValue
  action: () => void
  threshold: number
  icon: React.ElementType
}
export interface GestureActions {
  leftFirst?: GestureAction
  leftSecond?: GestureAction
  rightFirst?: GestureAction
  rightSecond?: GestureAction
}
export function GestureActionView(props: {
  children: React.ReactNode
  actions: GestureActions
}): React.ReactNode
export const make: typeof GestureActionView
