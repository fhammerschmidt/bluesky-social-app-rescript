import {type ThreadgateAllowUISetting} from '#/state/queries/threadgate'
import {type app} from '#/lexicons'

export function useFormState(
  postgate: app.bsky.feed.postgate.Main,
  onChangePostgate: (value: app.bsky.feed.postgate.Main) => void,
  settings: ThreadgateAllowUISetting[],
  onChangeSettings: (value: ThreadgateAllowUISetting[]) => void,
): {
  quotesEnabled: boolean
  onChangeQuotesEnabled: (enabled: boolean) => void
  noOneCanReply: boolean
  everyoneCanReply: boolean
  numberOfListsSelected: number
  toggleGroupValues: string[]
  toggleGroupOnChange: (values: string[]) => void
}
