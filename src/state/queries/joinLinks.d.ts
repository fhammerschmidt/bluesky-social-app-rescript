import {type $Typed, type Unknown$TypedObject} from '@atproto/lex'
import {type QueryClient, type UseQueryResult} from '@tanstack/react-query'

import {type StructuredQueryKey} from '#/state/queries/util'
import {type chat} from '#/lexicons'

export type KnownChatInvitePreview =
  | $Typed<chat.bsky.group.defs.JoinLinkPreviewView>
  | $Typed<chat.bsky.group.defs.DisabledJoinLinkPreviewView>
  | $Typed<chat.bsky.group.defs.InvalidJoinLinkPreviewView>
export type ChatInvitePreview = KnownChatInvitePreview | Unknown$TypedObject
type KeyArgs = {codes: string[]; hasSession: boolean}
type PreviewData = chat.bsky.group.getJoinLinkPreviews.$OutputBody
export function isKnownJoinLinkPreview(
  preview: unknown,
): preview is KnownChatInvitePreview
export function createJoinLinkPreviewQueryKey(
  args: KeyArgs,
): StructuredQueryKey<KeyArgs>
export function invalidateJoinLinkPreviewsForCode(
  queryClient: QueryClient,
  code: string,
): Promise<void>
export function setJoinLinkPreviewRequestedForCode(
  queryClient: QueryClient,
  code: string,
  requested: boolean,
): void
export function invalidateJoinLinkPreviewsForConvo(
  queryClient: QueryClient,
  convoId: string,
): Promise<void>
export function invalidateAllJoinLinkPreviews(
  queryClient: QueryClient,
): Promise<void>
export function useJoinLinkPreviewsQuery(args: {
  codes?: string[]
  hasSession: boolean
  staleTime?: number
  initialData?: PreviewData
}): UseQueryResult<PreviewData, Error>
export function usePrefetchJoinLinkPreviews(): (args: KeyArgs) => Promise<void>
export function useGetJoinLinkPreview(): (args: {
  code: string
  hasSession: boolean
}) => Promise<KnownChatInvitePreview | undefined>
