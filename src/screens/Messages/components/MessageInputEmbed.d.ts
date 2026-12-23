import {type ReactNode} from 'react'

export type MessageEmbedState =
  | {
      type: 'post'
      uri: string
      /**
       * The post was attached by the share menu (it passed the post in when
       * opening the chat), rather than pasted as a link.
       */
      fromShareMenu?: boolean
      /** How the share menu picked the chat, for metrics. */
      shareSource?: 'recentChat' | 'chatSearch'
    }
  | {type: 'invite'; code: string}

export function useMessageEmbed(): {
  embed: MessageEmbedState | undefined
  setEmbed: (embedUrl: string | undefined) => void
}
export function useExtractEmbedFromFacets(
  message: string,
  setEmbed: (embedUrl: string | undefined) => void,
): void
export function MessageInputEmbed(props: {
  embed: MessageEmbedState | undefined
  setEmbed: (embedUrl: string | undefined) => void
}): ReactNode
