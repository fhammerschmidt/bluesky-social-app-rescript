import {type UseMutationResult} from '@tanstack/react-query'
export function useRequestEmailVerification(): UseMutationResult<
  void,
  Error,
  void
>
