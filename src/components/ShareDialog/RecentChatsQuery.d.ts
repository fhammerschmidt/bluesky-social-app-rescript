import {type ConvoWithDetails} from '#/components/dms/util'
import {type chat} from '#/lexicons'
export declare function useRecentChats(options?: {
  layout?: 'row' | 'grid'
  enabled?: boolean
}):
  | {
      convo: ConvoWithDetails
      primaryMember: chat.bsky.actor.defs.ProfileViewBasic
    }[]
  | undefined
