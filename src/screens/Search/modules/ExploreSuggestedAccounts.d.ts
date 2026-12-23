import {type ReactElement} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {type InfiniteData} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
export function useLoadEnoughProfiles(props: {
  interest: string | null
  data?: InfiniteData<app.bsky.actor.searchActors.$OutputBody>
  isLoading: boolean
  isFetchingNextPage: boolean
  hasNextPage: boolean
  fetchNextPage: () => Promise<unknown>
}): {isReady: boolean}
export function SuggestedAccountsTabBar(props: {
  selectedInterest: string | null
  onSelectInterest: (interest: string | null) => void
  hideDefaultTab?: boolean
  defaultTabLabel?: string
}): ReactElement
export function SuggestedProfileCard(props: {
  profile: bsky.profile.AnyProfileView
  moderationOpts: ModerationOpts
  recId?: string
  position: number
}): ReactElement
