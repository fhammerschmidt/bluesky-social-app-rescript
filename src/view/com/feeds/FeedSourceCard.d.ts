import {type JSX} from 'react'
import {type StyleProp, type ViewStyle} from 'react-native'
import {type $Typed} from '@atproto/lex'

import {type FeedSourceInfo} from '#/state/queries/feedQueries'
import {type app} from '#/lexicons'

type FeedSourceCardProps = {
  feedUri: string
  feedData?:
    | $Typed<app.bsky.feed.defs.GeneratorView>
    | $Typed<app.bsky.graph.defs.ListView>
  style?: StyleProp<ViewStyle>
  showSaveBtn?: boolean
  showDescription?: boolean
  showLikes?: boolean
  pinOnSave?: boolean
  showMinimalPlaceholder?: boolean
  hideTopBorder?: boolean
  link?: boolean
}

export function FeedSourceCard(props: FeedSourceCardProps): JSX.Element
export function FeedSourceCardWithoutData(
  props: Omit<FeedSourceCardProps, 'feedData'>,
): JSX.Element
export function FeedSourceCardLoaded(props: {
  feedUri: string
  feed?: FeedSourceInfo
  style?: StyleProp<ViewStyle>
  showDescription?: boolean
  showLikes?: boolean
  showMinimalPlaceholder?: boolean
  hideTopBorder?: boolean
  link?: boolean
  error?: unknown
}): JSX.Element
