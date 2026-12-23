import {type ViewStyleProp} from '#/alf'
import type * as bsky from '#/types/bsky'

export type Size = 'xs' | 'sm' | 'md' | 'lg' | 'xl'
export function ProfileBadges(
  props: ViewStyleProp & {
    profile: bsky.profile.AnyProfileView
    interactive?: boolean
    /** Set when the badges are rendered inside Text, after a name. */
    inline?: boolean
    size: Size
    allowFontScaling?: boolean
  },
): React.ReactElement | null
