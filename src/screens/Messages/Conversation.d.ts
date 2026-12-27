import type {ReactNode} from 'react'

import type {
  CommonNavigatorParams,
  NativeStackScreenProps,
} from '#/lib/routes/types'
type Props = NativeStackScreenProps<
  CommonNavigatorParams,
  'MessagesConversation'
>
export declare function MessagesConversationScreen(props: Props): ReactNode
export declare function MessagesConversationScreenInner(props: Props): ReactNode
