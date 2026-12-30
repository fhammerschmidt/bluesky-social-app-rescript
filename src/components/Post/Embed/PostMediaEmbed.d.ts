import {type ComponentType} from 'react'

import {type Embed} from '#/types/bsky/post'
import {type CommonProps} from './PostEmbedTypes'
export const MediaEmbed: ComponentType<CommonProps & {embed: Embed}>
export const make: typeof MediaEmbed
