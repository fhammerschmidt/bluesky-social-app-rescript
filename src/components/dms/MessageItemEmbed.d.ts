import {type SharedValue} from 'react-native-reanimated'
import {type $Typed} from '@atproto/lex'

import {type app} from '#/lexicons'
export const MessageItemEmbed: React.MemoExoticComponent<
  (props: {
    embed: $Typed<app.bsky.embed.record.View>
    isFromSelf: boolean
    isGroupChat: boolean
    squaredTopCorner: boolean
    squaredBottomCorner: boolean
    highlightSV: SharedValue<number>
  }) => React.ReactNode
>
