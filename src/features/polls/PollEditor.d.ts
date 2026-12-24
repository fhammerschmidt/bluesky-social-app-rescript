import {type ComponentRef, type ReactElement} from 'react'
import {type View} from 'react-native'

import {type PollDraft, type PollEnd} from './pollState'
import {type PollTheme} from './pollThemes'

export function PollEditor(props: {
  poll: PollDraft
  hasQuestion: boolean
  questionErrorKey?: number
  onErrorShown?: (errorView: ComponentRef<typeof View>) => void
  onAddOption: () => void
  onRemoveOption: (optionId: string) => void
  onChangeOption: (optionId: string, text: string) => void
  onReorderOptions: (optionIds: string[]) => void
  onChangeEnd: (end: PollEnd) => void
  onChangeTheme: (theme: PollTheme) => void
  onRemove: () => void
  onFocus?: () => void
}): ReactElement
