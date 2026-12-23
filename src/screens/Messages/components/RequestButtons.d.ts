import {type ButtonProps} from '#/components/Button'
import {type ConvoWithDetails} from '#/components/dms/util'
import {type chat} from '#/lexicons'
export function RejectMenu(
  props: Omit<ButtonProps, 'onPress' | 'children' | 'label'> & {
    label?: string
    icon?: boolean
    convo: ConvoWithDetails
    profile: chat.bsky.actor.defs.ProfileViewBasic
    showDeleteConvo?: boolean
    currentScreen: 'list' | 'conversation'
  },
): React.ReactNode
export function AcceptChatButton(
  props: Omit<ButtonProps, 'onPress' | 'children' | 'label'> & {
    label?: string
    icon?: boolean
    convo: chat.bsky.convo.defs.ConvoView
    onAcceptConvo?: () => void
    currentScreen: 'list' | 'conversation'
  },
): React.ReactNode
export function DeleteChatButton(
  props: Omit<ButtonProps, 'children' | 'label'> & {
    label?: string
    icon?: boolean
    convo: chat.bsky.convo.defs.ConvoView
    currentScreen: 'list' | 'conversation'
  },
): React.ReactNode
