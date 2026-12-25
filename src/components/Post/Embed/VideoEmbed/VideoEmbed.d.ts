import {type ComponentType} from 'react'

import {type app} from '#/lexicons'

type Props = {
  embed: app.bsky.embed.video.View
  post?: app.bsky.feed.defs.PostView
}
export const VideoEmbed: ComponentType<Props>
export const make: typeof VideoEmbed
