import {type Interest} from '#/lib/interests'
import {
  type CommonNavigatorParams,
  type NativeStackScreenProps,
} from '#/lib/routes/types'
export function InterestsSettingsScreen(
  props: NativeStackScreenProps<CommonNavigatorParams, 'InterestsSettings'>,
): React.ReactElement
export function InterestButton(props: {interest: Interest}): React.ReactElement
export const make: typeof InterestsSettingsScreen
