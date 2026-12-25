import {type UseMutationResult} from '@tanstack/react-query'
export function useFetchHandle(): (handleOrDid: string) => Promise<string>
export function useUpdateHandleMutation(opts?: {
  onSuccess?: (handle: string) => void
}): UseMutationResult<void, Error, {handle: string}>
export function useFetchDid(): (handleOrDid: string) => Promise<string>
