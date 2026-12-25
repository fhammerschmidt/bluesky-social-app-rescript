import {type ModerationCause, type ModerationUI} from '@bsky/sdk/moderation'

import {type AppModerationCause} from '#/components/Pills'
import {type app} from '#/lexicons'

export const POST_META_NO_CONTENT_OFFSET: {paddingTop: number}
export const POST_EMBED_NO_CONTENT_OFFSET: {paddingTop: number}
export function maybeApplyGalleryOffsetStyles(
  placement: 'meta' | 'embed',
  props: {
    post: app.bsky.feed.defs.PostView
    modui: ModerationUI
    additionalCauses?: ModerationCause[] | AppModerationCause[]
  },
): {paddingTop: number} | {paddingTop?: undefined} | undefined
