import type {GestureResponderEvent} from 'react-native'

import type {TextStyleProp} from '#/alf'

export function ShowMoreTextButton(
  props: TextStyleProp & {
    onPress: (event: GestureResponderEvent) => void
  },
): React.ReactElement
