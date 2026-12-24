import {type $Typed} from '@atproto/lex'
import {
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type LinkMeta} from '#/lib/link-meta/link-meta'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

export type LiveNowConfig = {
  canGoLive: boolean
  currentAccountAllowedHosts: Set<string>
  defaultAllowedHosts: Set<string>
  allowedHostsExceptionsByDid: Map<string, Set<string>>
}
export const DEFAULT_ALLOWED_DOMAINS: string[]
export function useLiveNowConfig(): LiveNowConfig
type StatusView = app.bsky.actor.defs.StatusView
type LiveStatus = Omit<
  StatusView,
  'status' | 'embed' | 'expiresAt' | 'isActive' | 'isDisabled'
> & {
  status: 'app.bsky.actor.status#live'
  embed: $Typed<app.bsky.embed.external.View>
  expiresAt: NonNullable<StatusView['expiresAt']>
}
type DefaultStatus = {
  status: ''
  isActive: false
  isDisabled: false
  record: {}
  uri?: undefined
  cid?: undefined
  embed?: undefined
  expiresAt?: undefined
}
export function useActorStatus(
  actor?: bsky.profile.AnyProfileView,
):
  | DefaultStatus
  | (LiveStatus &
      (
        | {isActive: true; isDisabled: false}
        | {isActive: false; isDisabled: boolean}
      ))
export function isStatusValidForViewers(
  status: app.bsky.actor.defs.StatusView,
  config: LiveNowConfig,
): boolean
export function useLiveLinkMetaQuery(
  url: string | null,
): UseQueryResult<LinkMeta | undefined, Error>
export function useRemoveLiveStatusMutation(): UseMutationResult<
  void,
  Error,
  void,
  unknown
>
