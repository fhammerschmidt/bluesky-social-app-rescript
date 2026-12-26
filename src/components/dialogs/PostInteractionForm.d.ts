import {type ReactElement} from 'react'

import {type ThreadgateAllowUISetting} from '#/state/queries/threadgate'
import {type app} from '#/lexicons'

export type PostInteractionSettingsFormProps = {
  canSave?: boolean
  onSave: () => void
  isSaving?: boolean

  isDirty?: boolean
  persist?: boolean
  onChangePersist?: (v: boolean) => void

  postgate: app.bsky.feed.postgate.Main
  onChangePostgate: (v: app.bsky.feed.postgate.Main) => void

  threadgateAllowUISettings: ThreadgateAllowUISetting[]
  onChangeThreadgateAllowUISettings: (v: ThreadgateAllowUISetting[]) => void

  replySettingsDisabled?: boolean
  /** Votes on a poll follow the reply settings, so the labels mention voting. */
  hasPoll?: boolean
}

export function make(props: PostInteractionSettingsFormProps): ReactElement
