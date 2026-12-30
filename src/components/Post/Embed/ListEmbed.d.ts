import {type ComponentType} from 'react'

import {type EmbedType} from '#/types/bsky/post'
import {type CommonProps} from './PostEmbedTypes'

type Props = CommonProps & {embed: EmbedType<'list'>}
export const ListEmbed: ComponentType<Props>
export const ModeratedListEmbed: ComponentType<Props>
