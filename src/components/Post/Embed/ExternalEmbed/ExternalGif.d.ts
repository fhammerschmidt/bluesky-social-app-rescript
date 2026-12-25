import {type ComponentType} from 'react'

import {type EmbedPlayerParams} from '#/lib/strings/embedPlayer'
import {type app} from '#/lexicons'
export const ExternalGif: ComponentType<{
  link: app.bsky.embed.external.ViewExternal
  params: EmbedPlayerParams
}>

export const make: typeof ExternalGif
