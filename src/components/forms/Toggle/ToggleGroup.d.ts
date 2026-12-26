import {type PropsWithChildren, type ReactElement} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
export type GroupProps = PropsWithChildren<{
  type?: 'radio' | 'checkbox'
  values: string[]
  maxSelections?: number
  disabled?: boolean
  onChange: (value: string[]) => void
  label: string
  style?: StyleProp<ViewStyle>
}>
export function Group(props: GroupProps): ReactElement
export function useGroupContext(): {
  values: string[]
  disabled: boolean
  type: 'radio' | 'checkbox'
  maxSelectionsReached: boolean
  setFieldValue: (props: {name: string; value: boolean}) => void
}
