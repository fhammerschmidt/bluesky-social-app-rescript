import {type ComponentType} from 'react'

import {type EmbedType} from '#/types/bsky/post'
import {type CommonProps} from './PostEmbedTypes'

type Props = CommonProps & {embed: EmbedType<'feed'>}
export const FeedEmbed: ComponentType<Props>
export const ModeratedFeedEmbed: ComponentType<Props>
