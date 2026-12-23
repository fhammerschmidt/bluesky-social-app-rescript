import {type PanGesture} from 'react-native-gesture-handler'
import {type ModerationOpts} from '@bsky/sdk/moderation'

import {type TriggerProps} from '#/components/ContextMenu/types'
import {type chat} from '#/lexicons'
import type * as bsky from '#/types/bsky'
export let MessageContextMenu: React.MemoExoticComponent<
  (props: {
    message: chat.bsky.convo.defs.MessageView
    senderProfile?: bsky.profile.AnyProfileView
    moderationOpts: ModerationOpts | undefined
    children: TriggerProps['children']
    swipeGesture?: PanGesture
  }) => React.ReactNode
>
