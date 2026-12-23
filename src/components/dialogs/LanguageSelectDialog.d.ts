// Temporary TypeScript boundary until remaining callers move to ReScript.
import {type DialogControlProps} from '#/components/Dialog'
type InnerProps = {
  titleText?: React.ReactNode
  subtitleText?: React.ReactNode
  currentLanguages?: string[]
  onSelectLanguages?: (languages: string[]) => void
  maxLanguages?: number
}
export function DialogInner(props: InnerProps): React.JSX.Element
export function LanguageSelectDialog(
  props: Omit<InnerProps, 'onSelectLanguages'> & {
    control: DialogControlProps
    onSelectLanguages: (languages: string[]) => void
  },
): React.JSX.Element
