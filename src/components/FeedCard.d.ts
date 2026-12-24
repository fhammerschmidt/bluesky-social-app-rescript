import {type JSX, type ReactNode} from 'react'

import {type ButtonProps} from '#/components/Button'
import {type LinkProps} from '#/components/Link'
import {type RichTextProps} from '#/components/RichText'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
type Props = {view: app.bsky.feed.defs.GeneratorView; onPress?: () => void}
export type SavedFeedAction = 'save' | 'unsave' | 'pin' | 'unpin'
export function Default(
  props: Props & {onSavedFeedChange?: (action: SavedFeedAction) => void},
): JSX.Element
export function Link(
  props: Props & Omit<LinkProps, 'to' | 'label'>,
): JSX.Element
export function Outer(props: {children: ReactNode}): JSX.Element
export function Header(props: {children: ReactNode}): JSX.Element
export type AvatarProps = {src: string | undefined; size?: number}
export function Avatar(props: AvatarProps): JSX.Element
export function AvatarPlaceholder(props: Omit<AvatarProps, 'src'>): JSX.Element
export function TitleAndByline(props: {
  title: string
  creator?: bsky.profile.AnyProfileView
  uri?: string
}): JSX.Element
export function TitleAndBylinePlaceholder(props: {
  creator?: boolean
}): JSX.Element
export function Description(
  props: {description?: string} & Partial<RichTextProps>,
): JSX.Element | null
export function DescriptionPlaceholder(): JSX.Element
export function Likes(props: {count: number}): JSX.Element
export function SaveButton(
  props: {
    view: app.bsky.feed.defs.GeneratorView | app.bsky.graph.defs.ListView
    pin?: boolean
    text?: boolean
    onSavedFeedChange?: (action: SavedFeedAction) => void
  } & Partial<ButtonProps>,
): JSX.Element | null
export function createProfileFeedHref(props: {
  feed: app.bsky.feed.defs.GeneratorView
}): string
