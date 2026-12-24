import {type ReactElement} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
import type * as bsky from '#/types/bsky'

export function GoLiveDialog(props: {
  control: DialogControlProps
  profile: bsky.profile.AnyProfileView
}): ReactElement
