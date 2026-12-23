import {type ComponentProps, type ReactElement, type ReactNode} from 'react'

import {type ViewStyleProp} from '#/alf'
import {type ButtonIcon} from '#/components/Button'
import {type TextProps} from '#/components/Typography'
import {type app} from '#/lexicons'
type Feed = app.bsky.feed.defs.GeneratorView
export function Container(
  props: {children: ReactNode; bottomBorder?: boolean} & ViewStyleProp,
): ReactElement
export function FeedLink(props: {
  feed: Feed
  children?: ReactNode
}): ReactElement
export function FeedAvatar(props: {feed: Feed}): ReactElement
export function Icon(
  props: Pick<ComponentProps<typeof ButtonIcon>, 'icon' | 'size'>,
): ReactElement
export function TitleText(props: TextProps): ReactElement
export function SubtitleText(props: TextProps): ReactElement
export function SearchButton(props: {
  label: string
  metricsTag: 'suggestedAccounts' | 'suggestedFeeds'
  onPress?: () => void
}): ReactElement
export function EllipsisButton(props: {
  label: string
  onPress?: () => void
}): ReactElement
export function PinButton(props: {feed: Feed}): ReactElement
