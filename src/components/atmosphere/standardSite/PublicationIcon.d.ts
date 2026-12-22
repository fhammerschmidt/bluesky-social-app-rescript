import {type ReactElement} from 'react'

import {type app} from '#/lexicons'

export function publicationIcon(props: {
  view: app.bsky.embed.external.ViewArticlePublication
  size: number
  author?: app.bsky.actor.defs.ProfileViewBasic
}): ReactElement
