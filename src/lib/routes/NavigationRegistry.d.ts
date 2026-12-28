import {type FlatNavigatorParams} from '#/lib/routes/types'
import {type createNativeStackNavigatorWithAuth} from '#/view/shell/createNativeStackNavigatorWithAuth'
export function commonScreens(
  stack: ReturnType<
    typeof createNativeStackNavigatorWithAuth<FlatNavigatorParams>
  >,
  unreadCountLabel?: string,
): React.JSX.Element
