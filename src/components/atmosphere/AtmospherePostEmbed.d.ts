import {type ComponentType} from 'react'

import {type CommonProps} from '#/components/Post/Embed/PostEmbedTypes'
import {type app} from '#/lexicons'
import {type AtmosphereContent} from './atmosphereContent'
type Content = Exclude<AtmosphereContent, {type: 'livestream'}>
export function getAtmospherePostEmbedContent(
  view: app.bsky.embed.external.View,
): Content | undefined
export const AtmospherePostEmbed: ComponentType<
  CommonProps & {
    content: Content
    external: app.bsky.embed.external.ViewExternal
  }
>
export const make: typeof AtmospherePostEmbed
