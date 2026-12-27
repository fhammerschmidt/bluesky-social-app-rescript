import {type ReactNode} from 'react'
import {type NativeStackScreenProps} from '@react-navigation/native-stack'

import {type MessagesTabNavigatorParams} from '#/lib/routes/types'
import {type DialogControlProps} from '#/components/Dialog'
import {type chat} from '#/lexicons'
type Props = NativeStackScreenProps<MessagesTabNavigatorParams, 'Messages'>
type ChatStatus = chat.bsky.actor.getStatus.$OutputBody
export declare function MessagesScreen(props: Props): ReactNode
export declare function MessagesScreenInner(props: Props): ReactNode
export declare function ChatList(props: {
  selectedChat?: string
  newChatControl: DialogControlProps
  chatStatus: ChatStatus | undefined
}): ReactNode
export declare function Header(props: {
  newChatControl: DialogControlProps
  chatStatus: ChatStatus | undefined
}): ReactNode
