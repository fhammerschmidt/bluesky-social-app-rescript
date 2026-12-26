type t = {
  postThreadQueryKey: ThreadQueryKeys.key,
  postThreadOtherQueryKey: ThreadQueryKeys.otherKey,
}

let usePostThreadContext: unit => Nullable.t<t>
type props = {children: React.element, context: Nullable.t<t>}
let \"PostThreadContextProvider": React.component<props>
let make: React.component<props>
