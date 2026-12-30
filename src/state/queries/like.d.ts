import {type AtUriString} from '@atproto/syntax'
export declare function useLikeMutation(): import('@tanstack/react-query').UseMutationResult<
  {
    uri: AtUriString
  },
  Error,
  {
    uri: string
    cid: string
  },
  unknown
>
export declare function useUnlikeMutation(): import('@tanstack/react-query').UseMutationResult<
  void,
  Error,
  {
    uri: string
  },
  unknown
>
