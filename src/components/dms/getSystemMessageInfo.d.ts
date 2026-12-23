import {type MessageDescriptor} from '@lingui/core'

import {type Props as SVGIconProps} from '#/components/icons/common'
import {type chat} from '#/lexicons'

export type SystemMessageAction =
  | {
      kind: 'profile'
      profile: chat.bsky.actor.defs.ProfileViewBasic
      displayName: string
    }
  | {kind: 'inviteLink'}

export type SystemMessageInfo = {
  message: MessageDescriptor
  Icon: React.ComponentType<SVGIconProps>
  action?: SystemMessageAction
}

export function getSystemMessageInfo(
  data: chat.bsky.convo.defs.SystemMessageView['data'],
  relatedProfiles: Map<string, chat.bsky.actor.defs.ProfileViewBasic>,
  opts?: {short: boolean},
): SystemMessageInfo | null
