import {type EmbedType} from '#/types/bsky/post'
import {type CommonProps} from './PostEmbedTypes'

export function ImageEmbed(
  props: CommonProps & {embed: EmbedType<'images'> | EmbedType<'gallery'>},
): React.JSX.Element | undefined
