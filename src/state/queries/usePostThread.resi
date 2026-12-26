type options = {anchor: Nullable.t<string>}
let usePostThread: options => PostThreadModel.thread
let \"PostThreadContextProvider": React.component<Context.props>
let usePostThreadContext: unit => Nullable.t<Context.t>
let useUpdatePostThreadThreadgateQueryCache: unit => QueryCache.threadgate => unit
let createPostThreadOtherQueryKey: ThreadQueryKeys.otherParams => ThreadQueryKeys.otherKey
let createPostThreadQueryKey: ThreadQueryKeys.params => ThreadQueryKeys.key
let postThreadQueryKeyRoot: string
