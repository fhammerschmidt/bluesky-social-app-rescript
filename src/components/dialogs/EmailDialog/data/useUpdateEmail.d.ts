import {type UseMutationResult} from '@tanstack/react-query'
export function useUpdateEmail(): UseMutationResult<
  {status: 'tokenRequired' | 'success'},
  Error,
  {email: string; token?: string}
>
