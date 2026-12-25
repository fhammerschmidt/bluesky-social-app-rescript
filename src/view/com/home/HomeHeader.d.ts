import {type ReactElement} from 'react'

import {type FeedSourceInfo} from '#/state/queries/feedQueries'
import {type RenderTabBarFnProps} from '#/view/com/pager/Pager'

export function HomeHeader(
  props: RenderTabBarFnProps & {
    testID?: string
    onPressSelected: () => void
    feeds: Pick<FeedSourceInfo, 'displayName' | 'uri'>[]
  },
): ReactElement
