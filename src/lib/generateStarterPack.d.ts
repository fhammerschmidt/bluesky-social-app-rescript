import {type Client} from '@atproto/lex'
import {type UseMutationResult} from '@tanstack/react-query'

import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'

export function createStarterPackList(props: {
  name: string
  description?: string
  descriptionFacets?: app.bsky.richtext.facet.Main[]
  profiles: bsky.profile.AnyProfileView[]
  client: Client
}): Promise<{uri: string; cid: string}>
export function useGenerateStarterPackMutation(props: {
  onSuccess: (value: {uri: string; cid: string}) => void
  onError: (e: Error) => void
}): UseMutationResult<{uri: string; cid: string}, Error, void>
