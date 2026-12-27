import type {ReactNode} from 'react'

import type {
  CommonNavigatorParams,
  NativeStackScreenProps,
} from '#/lib/routes/types'
type Props = NativeStackScreenProps<
  CommonNavigatorParams,
  'MessagesJoinRequests'
>
export declare function MessagesJoinRequestsScreen(props: Props): ReactNode
