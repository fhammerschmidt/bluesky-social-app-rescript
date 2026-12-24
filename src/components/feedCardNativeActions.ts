import {type GestureResponderEvent} from 'react-native'

import {logger} from '#/logger'
import {
  type useAddSavedFeedsMutation,
  type useRemoveFeedMutation,
} from '#/state/queries/preferences'
import * as Toast from './Toast'

// Native catch boundary: preserve arbitrary JS thrown values and the original
// async event, mutation, callback, and notification order.
export async function toggleFeedSave(
  args: {
    savedFeedConfig:
      | Parameters<ReturnType<typeof useRemoveFeedMutation>['mutateAsync']>[0]
      | undefined
    saveFeeds: ReturnType<typeof useAddSavedFeedsMutation>['mutateAsync']
    removeFeed: ReturnType<typeof useRemoveFeedMutation>['mutateAsync']
    uri: string
    type: 'feed' | 'list'
    pin?: boolean
    onSavedFeedChange?: (action: 'save' | 'unsave' | 'pin' | 'unpin') => void
    successMessage: () => string
    failureMessage: () => string
  },
  e: GestureResponderEvent,
) {
  const {
    savedFeedConfig,
    saveFeeds,
    removeFeed,
    uri,
    type,
    pin,
    onSavedFeedChange,
    successMessage,
    failureMessage,
  } = args
  e.preventDefault()
  e.stopPropagation()
  const pinned = pin || false
  try {
    if (savedFeedConfig) {
      await removeFeed(savedFeedConfig)
      onSavedFeedChange?.(pin ? 'unpin' : 'unsave')
    } else {
      await saveFeeds([{type, value: uri, pinned}])
      onSavedFeedChange?.(pin ? 'pin' : 'save')
    }
    Toast.show(successMessage())
  } catch (err) {
    // The original passed the arbitrary native catch value directly to the logger.
    logger.error(err as Parameters<typeof logger.error>[0], {
      message: 'FeedCard: failed to update feeds',
      pin,
    })
    Toast.show(failureMessage(), {type: 'error'})
  }
}
