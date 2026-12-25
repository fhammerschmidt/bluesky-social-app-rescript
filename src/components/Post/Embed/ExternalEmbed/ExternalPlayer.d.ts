import {type ComponentType} from 'react'

import {type EmbedPlayerParams} from '#/lib/strings/embedPlayer'
import {type app} from '#/lexicons'
export const ExternalPlayer: ComponentType<{
  link: app.bsky.embed.external.ViewExternal
  params: EmbedPlayerParams
  post?: app.bsky.feed.defs.PostView
}>

export const make: typeof ExternalPlayer
