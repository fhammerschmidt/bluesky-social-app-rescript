import type {I18n} from '@lingui/core'

export function TimeElapsed(props: {
  timestamp: string
  children: ({timeElapsed}: {timeElapsed: string}) => React.ReactElement
  timeToString?: (i18n: I18n, timeElapsed: string) => string
}): React.ReactElement
