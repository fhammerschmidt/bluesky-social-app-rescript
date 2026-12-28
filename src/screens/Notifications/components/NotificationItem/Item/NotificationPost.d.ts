import {type ComponentType, type ReactNode} from 'react'

import {type ParentPost} from '#/state/queries/notifications/grouped/types'
import {type Props as SVGIconProps} from '#/components/icons/common'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
export function Author(props: {profile: bsky.profile.AnyProfileView}): ReactNode
export function ContextLine(props: {
  icon: ComponentType<SVGIconProps>
  children: ReactNode
}): ReactNode
export function ReplyContext(props: {
  parent: ParentPost
  variant?: 'reply' | 'inReply'
}): ReactNode
export function PostBody(props: {post: app.bsky.feed.defs.PostView}): ReactNode
export function RecordCard(props: {
  embed: app.bsky.embed.record.View
}): ReactNode
export function PostActions(props: {
  post: app.bsky.feed.defs.PostView
}): ReactNode
