import {type MessageDescriptor} from '@lingui/core'

import {type ThreadgateAllowUISetting} from '#/state/queries/threadgate'
import {type app} from '#/lexicons'
import {type PostInteractionSettingsDialogProps} from './PostInteractionSettingsDialog'

export function useController(props: PostInteractionSettingsDialogProps): {
  translate: (descriptor: MessageDescriptor) => string
  phase: 'waiting' | 'ready'
  isSaving: boolean
  isThreadgateOwnedByViewer: boolean
  postgateValue: app.bsky.feed.postgate.Main
  allowUIValue: ThreadgateAllowUISetting[]
  setEditedPostgate: (record: app.bsky.feed.postgate.Main) => void
  setEditedAllowUISettings: (settings: ThreadgateAllowUISetting[]) => void
  onSave: () => Promise<void>
}
