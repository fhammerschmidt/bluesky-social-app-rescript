import type {ModerationUI} from '@bsky/sdk/moderation'

import type {PickerImage} from '#/lib/media/picker.shared'
export function UserBanner(props: {
  type?: 'labeler' | 'default'
  banner?: string | null
  moderation?: ModerationUI
  onSelectNewBanner?: (img: PickerImage | null) => void
}): React.ReactElement
