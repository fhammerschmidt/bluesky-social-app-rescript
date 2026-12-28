import {type ReactNode} from 'react'

import {type app} from '#/lexicons'

export function AtmosphereCardMenu(
  props: (
    | {type: 'article'; item: app.bsky.embed.external.ViewArticle}
    | {type: 'photo'; item: app.bsky.embed.external.ViewGallery}
    | {
        type: 'publication'
        item: app.bsky.embed.external.ViewArticlePublication
      }
  ) & {
    reportableTypes: readonly string[]
    author?: app.bsky.actor.defs.ProfileViewBasic
    variant?: 'filled' | 'ghost'
    includeSharing?: boolean
    children?: ReactNode
  },
): ReactNode
