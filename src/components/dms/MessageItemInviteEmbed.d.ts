import {type SharedValue} from 'react-native-reanimated'
import {type $Typed} from '@atproto/lex'

import {type chat} from '#/lexicons'
export const MessageItemInviteEmbed: React.MemoExoticComponent<
  (props: {
    embed: $Typed<chat.bsky.embed.joinLink.View>
    isFromSelf: boolean
    isGroupChat: boolean
    squaredTopCorner: boolean
    squaredBottomCorner: boolean
    highlightSV: SharedValue<number>
  }) => React.ReactNode
>
