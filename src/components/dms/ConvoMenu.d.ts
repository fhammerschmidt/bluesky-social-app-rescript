import {type ModerationCause} from '@bsky/sdk/moderation'

import {type Shadow} from '#/state/cache/types'
import {type ViewStyleProp} from '#/alf'
import {type ConvoWithDetails} from '#/components/dms/util'
import {type MenuControlProps} from '#/components/Menu'
import type * as bsky from '#/types/bsky'
export const ConvoMenu: React.NamedExoticComponent<{
  convo: ConvoWithDetails
  profile: Shadow<bsky.profile.AnyProfileView>
  control?: MenuControlProps
  currentScreen: 'list' | 'conversation'
  showMarkAsRead?: boolean
  hideTrigger?: boolean
  blockInfo: {listBlocks: ModerationCause[]; userBlock?: ModerationCause}
  style?: ViewStyleProp['style']
}>
