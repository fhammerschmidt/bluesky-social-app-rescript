import {
  type UseMutationResult,
  type UseQueryResult,
} from '@tanstack/react-query'

import {type com} from '#/lexicons'
export function RQKEY(): string[]
export function useAppPasswordsQuery(): UseQueryResult<
  com.atproto.server.listAppPasswords.AppPassword[]
>
export function useAppPasswordCreateMutation(): UseMutationResult<
  com.atproto.server.createAppPassword.$OutputBody,
  Error,
  {name: string; privileged: boolean}
>
export function useAppPasswordDeleteMutation(): UseMutationResult<
  void,
  Error,
  {name: string}
>
