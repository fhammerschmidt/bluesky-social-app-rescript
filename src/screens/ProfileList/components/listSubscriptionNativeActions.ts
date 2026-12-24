import {type app} from '#/lexicons'

type SavedFeed = app.bsky.actor.defs.SavedFeed
type NewSavedFeed = Pick<SavedFeed, 'type' | 'value' | 'pinned'>

// Preserve arbitrary JS rejection identity and catch synchronous errors raised
// by the mutation or its success handler, in the original async turn.
export async function listModerationAction(
  action: () => Promise<unknown>,
  success: () => void,
  failure: (error: unknown) => void,
) {
  try {
    await action()
    success()
  } catch (error) {
    failure(error)
  }
}

export async function togglePinnedList({
  confirm,
  pinnedMessage,
  config,
  uri,
  updateSavedFeeds,
  addSavedFeeds,
  showPinned,
  onSaved,
  onError,
}: {
  confirm: () => void
  pinnedMessage: () => string
  config: SavedFeed | undefined
  uri: string
  updateSavedFeeds: (feeds: SavedFeed[]) => Promise<unknown>
  addSavedFeeds: (feeds: NewSavedFeed[]) => Promise<unknown>
  showPinned: (message: string) => void
  onSaved: () => void
  onError: (error: unknown) => void
}) {
  confirm()
  const message = pinnedMessage()
  try {
    if (config) {
      const pinned = !config.pinned
      await updateSavedFeeds([{...config, pinned}])
      showPinned(message)
    } else {
      await addSavedFeeds([{type: 'list', value: uri, pinned: true}])
      onSaved()
    }
  } catch (error) {
    onError(error)
  }
}

// Preserve the sequential original async turns and arbitrary rejection values.
// The second viewer-state read intentionally happens after the first await.
export async function unsubscribeHiddenList({
  setProcessing,
  isMuted,
  isBlocked,
  unmute,
  unblock,
  unmuteFailure,
  unblockFailure,
  success,
}: {
  setProcessing: (value: boolean) => void
  isMuted: () => boolean
  isBlocked: () => boolean
  unmute: () => Promise<unknown>
  unblock: () => Promise<unknown>
  unmuteFailure: (error: unknown) => void
  unblockFailure: (error: unknown) => void
  success: () => void
}) {
  setProcessing(true)
  if (isMuted()) {
    try {
      await unmute()
    } catch (error) {
      setProcessing(false)
      unmuteFailure(error)
      return
    }
  }
  if (isBlocked()) {
    try {
      await unblock()
    } catch (error) {
      setProcessing(false)
      unblockFailure(error)
      return
    }
  }
  success()
  setProcessing(false)
}

export async function removeHiddenList(
  remove: () => Promise<unknown>,
  success: () => void,
  failure: (error: unknown) => void,
  setProcessing: (value: boolean) => void,
) {
  try {
    await remove()
    success()
  } catch (error) {
    failure(error)
  }
  setProcessing(false)
}
