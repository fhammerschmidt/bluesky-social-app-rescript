import {type ConvoWithDetails} from '#/components/dms/util'
import {type chat} from '#/lexicons'
import {
  type ConvoError,
  type ConvoItem,
  type ConvoState,
  type ConvoStateReady,
  type ConvoStatus,
} from './ConvoStateTypes'

type Methods = Pick<
  ConvoStateReady,
  | 'deleteMessage'
  | 'sendMessage'
  | 'fetchMessageHistory'
  | 'markConvoAccepted'
  | 'addReaction'
  | 'removeReaction'
>
export declare function generate(input: {
  status: ConvoStatus
  convo: ConvoWithDetails | undefined
  error: ConvoError | undefined
  isFetchingHistory: boolean
  hasAllHistory: boolean
  methods: Methods
  relatedProfiles: Map<string, chat.bsky.actor.defs.ProfileViewBasic>
  getItems: () => ConvoItem[]
}): ConvoState
