import {type Client} from '@atproto/lex'
import {type AtUriString, type CidString} from '@atproto/syntax'
import {
  type InfiniteData,
  type QueryClient,
  type UseInfiniteQueryResult,
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type app} from '#/lexicons'

export const RQKEY_getActivitySubscriptions: string[]
export const RQKEY_getNotificationDeclaration: string[]
export function useActivitySubscriptionsQuery(): UseInfiniteQueryResult<
  InfiniteData<app.bsky.notification.listActivitySubscriptions.$OutputBody>,
  Error
>
export function useNotificationDeclarationQuery(): UseQueryResult<
  {
    value: app.bsky.notification.declaration.Main
    uri?: AtUriString
    cid?: CidString
  },
  Error
>
export function useNotificationDeclarationMutation(): UseMutationResult<
  Awaited<ReturnType<Client['put']>>,
  Error,
  app.bsky.notification.declaration.Main
>
export function findAllProfilesInQueryData(
  queryClient: QueryClient,
  did: string,
): Generator<app.bsky.actor.defs.ProfileView, void>
