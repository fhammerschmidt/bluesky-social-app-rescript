import {type app} from '#/lexicons'
import {type EditableImage} from './editPostUtil'
export function hasImagesEmbed(
  embed: app.bsky.feed.defs.PostView['embed'],
): boolean
export function getQuoteEmbed(
  embed: app.bsky.feed.defs.PostView['embed'],
): app.bsky.feed.defs.PostView['embed']
export function EditPostImages(props: {
  images: EditableImage[]
  alts: string[]
  onChangeAlt: (index: number, alt: string) => void
}): React.ReactNode
export const make: typeof EditPostImages
