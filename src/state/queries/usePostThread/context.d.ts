import {
  type createPostThreadOtherQueryKey,
  type createPostThreadQueryKey,
} from '#/state/queries/usePostThread/ThreadQueryKeys'

export type PostThreadContextType = {
  postThreadQueryKey: ReturnType<typeof createPostThreadQueryKey>
  postThreadOtherQueryKey: ReturnType<typeof createPostThreadOtherQueryKey>
}
export function usePostThreadContext(): PostThreadContextType | undefined
export function PostThreadContextProvider(props: {
  children: React.ReactNode
  context?: PostThreadContextType
}): React.JSX.Element
