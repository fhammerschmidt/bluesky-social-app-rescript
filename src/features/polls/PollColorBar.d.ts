import {type ReactElement} from 'react'

import {type PollTheme} from './pollThemes'

export function PollColorBar(props: {
  value: PollTheme
  onChange: (theme: PollTheme) => void
}): ReactElement
