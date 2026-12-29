import {type GestureResponderEvent, type View} from 'react-native'

export function getMenuSourceViewTag(
  trigger: React.ComponentRef<typeof View> | null,
  event?: GestureResponderEvent,
): number | undefined
