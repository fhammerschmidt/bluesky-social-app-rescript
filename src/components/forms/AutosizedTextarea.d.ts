import {type TextInput, type TextInputProps} from 'react-native'

export type AutosizedTextareaProps = Omit<TextInputProps, 'multiline'> & {
  ref?: React.Ref<React.ComponentRef<typeof TextInput>>
  label: string
  minRows?: number
  maxRows?: number
  onUpdateHeight?: (height: number) => void
  /**
   * In some cases, like on native, we may not pass in an actual `value` prop.
   * This prop allows native platforms to know if the field was cleared and
   * thereby reset its height. This is a small hack required because Android's
   * height is driven by state, while iOS needs an explicit minimum height when
   * cleared programmatically.
   *
   * If you notice height calculation issues after clearing the field on a
   * native platform, check if this value is being populated and cleared
   * properly in the parent component.
   */
  rawValue?: string
}

export function AutosizedTextarea(
  props: AutosizedTextareaProps,
): React.ReactElement
export const make: typeof AutosizedTextarea
