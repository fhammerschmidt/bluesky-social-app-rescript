import {type chat} from '#/lexicons'

export const MESSAGE_HIGHLIGHT_DURATION_MS: 1500

type HighlightedMessage = {
  id: string
  /**
   * Bumped on every highlight so that re-tapping the same reply re-triggers the
   * flash even while the previous highlight is still active.
   */
  key: number
}

type MessageRepliesContextType = {
  /**
   * The message currently staged for reply in the composer, or null.
   */
  replyTo: chat.bsky.convo.defs.MessageView | null
  setReply: (message: chat.bsky.convo.defs.MessageView) => void
  clearReply: () => void
  /**
   * Scroll the list to a message, if it's currently loaded, and flash it. No-op
   * otherwise.
   */
  scrollToMessage: (messageId: string) => void
  /**
   * The message to flash, or null. Consumers compare against their own id.
   */
  highlightedMessage: HighlightedMessage | null
}

export function useMessageReplies(): MessageRepliesContextType
export function MessageRepliesProvider(props: {
  children: React.ReactNode
  scrollToMessage: (messageId: string) => boolean
}): React.ReactNode
