import {type EmbedType} from '#/types/bsky/post'
import {type CommonProps} from './types'

export function ImageEmbed(
  props: CommonProps & {embed: EmbedType<'images'> | EmbedType<'gallery'>},
): React.JSX.Element | undefined
