import {type ReactNode} from 'react'

import {type Metrics} from '#/analytics'
import type * as bsky from '#/types/bsky'
type FollowLogContext = Metrics['profile:follow']['logContext'] &
  Metrics['profile:unfollow']['logContext']
type Profile = bsky.profile.AnyProfileView
type Pack = bsky.starterPack.AnyStarterPackView
export function getStarterPackName(starterPack: Pack): string | undefined
export function HeadlineWithButton(props: {
  button: ReactNode
  children: ReactNode
}): ReactNode
export function FollowButton(props: {
  profile: Profile
  logContext: FollowLogContext
}): ReactNode
export function SayHelloButton(props: {profile: Profile}): ReactNode
export function hasSocialProof(profile: Profile): boolean
export function SocialProof(props: {
  profile: Profile
  variant: 'long' | 'short'
}): ReactNode
export function ViaStarterPack(props: {starterPack: Pack}): ReactNode
export function StarterPackCard(props: {starterPack: Pack}): ReactNode
export function ActorList(props: {
  actors: Profile[]
  starterPack?: Pack
  children?: ReactNode
}): ReactNode
export function ShowMoreActorsButton(props: {
  isLoading: boolean
  onPress: () => void
}): ReactNode
export function ActorListItem(props: {
  profile: Profile
  starterPack?: Pack
}): ReactNode
