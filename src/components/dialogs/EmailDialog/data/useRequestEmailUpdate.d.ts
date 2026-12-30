import {type UseMutationResult} from '@tanstack/react-query'
export function useRequestEmailUpdate(): UseMutationResult<
  {tokenRequired: boolean},
  Error,
  void
>
