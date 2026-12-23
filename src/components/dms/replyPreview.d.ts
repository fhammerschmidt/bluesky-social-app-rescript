import {type chat} from '#/lexicons'
export function useReplyPreviewText(): (
  message: chat.bsky.convo.defs.MessageView,
) => {text: string; subtle: boolean}
