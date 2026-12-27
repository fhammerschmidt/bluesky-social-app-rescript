import {type ComponentType} from 'react'
import {type AtUri} from '@atproto/syntax'

import {type LinkProps} from '#/components/Link'
import type * as Prompt from '#/components/Prompt'
import {type Metrics} from '#/analytics'
import {type app} from '#/lexicons'
export const TrendingTopicsPrompt: ComponentType<{
  control: Prompt.PromptControlProps
  onConfirm: () => void
}>
export const TrendingTopicLink: ComponentType<
  {
    topic: app.bsky.unspecced.defs.TrendView
    metricContext: Metrics['trendingTopic:seen']['context']
    rank: number
    recId?: string
  } & Omit<LinkProps, 'to' | 'label'>
>
export function useTrendingTopicSeen(
  context: Metrics['trendingTopic:seen']['context'],
  feedUri: string | undefined,
  rank: number,
  recId?: string,
  feedSliceIndex?: number,
): void
export function getTrendingTopicFeedUri(
  topic: Pick<app.bsky.unspecced.defs.TrendView, 'link'>,
): string | undefined
type ParsedTrendingTopic =
  | {
      type: 'topic' | 'tag' | 'starter-pack' | 'unknown'
      label: string
      displayName: string
      url: string
      uri: undefined
    }
  | {
      type: 'profile' | 'feed'
      label: string
      displayName: string
      url: string
      uri: AtUri
    }
export function useTopic(
  raw: app.bsky.unspecced.defs.TrendView,
): ParsedTrendingTopic
