import {type AtUriString} from '@atproto/syntax'
import {
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type ImageMeta} from '#/state/ComposerImageState'
import {type app} from '#/lexicons'
export const RQKEY_ROOT: 'list'
export function RQKEY(uri: string): string[]
export function useListQuery(
  uri?: string,
): UseQueryResult<app.bsky.graph.defs.ListView>
export function useReferenceListOptOutMutation(props: {
  list: app.bsky.graph.defs.ListView
  onError: (error: Error) => void
  onSuccess?: (action: 'optOut' | 'undo') => void
}): UseMutationResult<
  {
    referenceListOptOut: AtUriString | undefined
    didObserveRequestedState: boolean
  },
  Error,
  {referenceListOptOut?: string},
  {previous?: app.bsky.graph.defs.ListView}
>
export interface ListCreateMutateParams {
  purpose: string
  name: string
  description: string
  descriptionFacets: app.bsky.richtext.facet.Main[] | undefined
  avatar: ImageMeta | null | undefined
}
export interface ListMetadataMutateParams {
  uri: string
  name: string
  description: string
  descriptionFacets: app.bsky.richtext.facet.Main[] | undefined
  avatar: ImageMeta | null | undefined
}
export function useListCreateMutation(): UseMutationResult<
  {uri: string; cid: string},
  Error,
  ListCreateMutateParams
>
export function useListMetadataMutation(): UseMutationResult<
  {uri: string; cid: string},
  Error,
  ListMetadataMutateParams
>
export function useListDeleteMutation(): UseMutationResult<
  void,
  Error,
  {uri: string}
>
export function useListMuteMutation(): UseMutationResult<
  void,
  Error,
  {uri: string; mute: boolean}
>
export function useListBlockMutation(): UseMutationResult<
  void,
  Error,
  {uri: string; block: boolean}
>
