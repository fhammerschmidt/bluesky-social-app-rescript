import {type UseMutationResult} from '@tanstack/react-query'
export function useConfirmEmail(options?: {
  onSuccess?: () => void
  onError?: () => void
}): UseMutationResult<void, Error, {token: string}, unknown>
