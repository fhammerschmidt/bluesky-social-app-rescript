import {type ReactElement} from 'react'

import type * as ssTypes from '#/components/Post/Embed/StandardSiteEmbed/types'
export function StandardSiteMetaRow(
  props: ssTypes.CommonProps &
    ssTypes.PreviewProps & {
      type?: 'document' | 'publication'
    },
): ReactElement | null
