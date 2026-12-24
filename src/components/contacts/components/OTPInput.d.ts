import {type TextInput} from 'react-native'
export function OTPInput(props: {
  label: string
  value: string
  onChange: (text: string) => void
  ref?: React.Ref<React.ComponentRef<typeof TextInput>>
  numberOfDigits?: number
  onComplete?: (code: string) => void
}): React.ReactNode
