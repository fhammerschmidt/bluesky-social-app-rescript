import type {ModerationUI} from '@bsky/sdk/moderation'
import type {JSX} from 'react'

import type {LinkProps} from '#/components/Link'
import type {app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

export {
  Avatar,
  AvatarPlaceholder,
  Description,
  Header,
  Outer,
  SaveButton,
  TitleAndBylinePlaceholder,
} from '#/components/FeedCard'

type Props = {view: app.bsky.graph.defs.ListView; showPinButton?: boolean}
export function Default(
  props: Props & Omit<LinkProps, 'to' | 'label' | 'children'>,
): JSX.Element
export function Link(
  props: Props & Omit<LinkProps, 'to' | 'label'>,
): JSX.Element
export function TitleAndByline(props: {
  title: string
  creator?: bsky.profile.AnyProfileView
  purpose?: app.bsky.graph.defs.ListView['purpose']
  modUi?: ModerationUI
}): JSX.Element
export function createProfileListHref(props: {
  list: app.bsky.graph.defs.ListView
}): string
