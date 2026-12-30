import {type ComponentType} from 'react'

import {type EmbedType} from '#/types/bsky/post'
import {
  type CommonProps,
  type EmbedProps,
  type PostEmbedViewContext,
} from './PostEmbedTypes'
export {PostEmbedViewContext} from './PostEmbedTypes'
export const Embed: ComponentType<EmbedProps>
export const make: typeof Embed
export const QuoteEmbed: ComponentType<
  Omit<CommonProps, 'viewContext'> & {
    embed: EmbedType<'post'>
    viewContext?: PostEmbedViewContext
    linkDisabled?: boolean
  }
>
export const PostDetachedEmbed: ComponentType<{
  embed: EmbedType<'post_detached'>
}>
