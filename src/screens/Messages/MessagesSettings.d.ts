import {type NativeStackScreenProps} from '@react-navigation/native-stack'

import {type CommonNavigatorParams} from '#/lib/routes/types'

type Props = NativeStackScreenProps<CommonNavigatorParams, 'MessagesSettings'>
export function MessagesSettingsScreen(props: Props): React.ReactNode
export function MessagesSettingsScreenInner(props: Props): React.ReactNode
export const make: typeof MessagesSettingsScreen
