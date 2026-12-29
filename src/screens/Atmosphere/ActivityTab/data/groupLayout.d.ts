import {type AtUriString} from '@atproto/syntax'

import {type app} from '#/lexicons'
import {type ActivityCardRow, type ActivityGroupItem} from './rows'
export type ActivityGroupLayout = {
  /** Compact cards, in order, below the lead card. */
  compact: ActivityGroupItem[]
  /** The "N more" row below the compact cards. */
  more?: {
    /** Every subject the row opens, hydrated or not. */
    uris: AtUriString[]
    /** The drawable items among `uris`, which it can show and name. */
    items: ActivityGroupItem[]
  }
}

type Publication = app.bsky.embed.external.ViewArticlePublication

/**
 * One image in the "more" row's stack: a plain image, or a publication's icon
 * (see `PublicationIcon`). `key` identifies the picture, to show each once.
 */
export type MoreRowImage = {key: string} & (
  {type: 'image'; uri: string} | {type: 'publication'; view: Publication}
)

export function getActivityGroupLayout(
  row: ActivityCardRow,
): ActivityGroupLayout | undefined
export function getMoreRowImages(items: ActivityGroupItem[]): MoreRowImage[]
