open ThreadQueryModel

type params = {view: [#tree | #linear], below: float}

type options = {
  queryClient: ReactQuery.client,
  postThreadQueryKey: ThreadQueryKeys.key,
  postThreadOtherQueryKey: ThreadQueryKeys.otherKey,
  params: params,
}

type mutator = {
  insertReplies: (string, array<apiItem>) => unit,
  deletePost: apiItem => unit,
}

type cacheData = {thread: array<apiItem>}

let createCacheMutator: options => mutator
let copyThread: array<apiItem> => array<apiItem>
let copyWithThread: (cacheData, array<apiItem> => array<apiItem>) => cacheData
