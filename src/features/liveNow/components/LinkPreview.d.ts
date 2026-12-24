import {type ReactElement} from 'react'

import {type LinkMeta} from '#/lib/link-meta/linkMeta'

export function LinkPreview(props: {
  linkMeta?: LinkMeta
  loading: boolean
}): ReactElement | null
