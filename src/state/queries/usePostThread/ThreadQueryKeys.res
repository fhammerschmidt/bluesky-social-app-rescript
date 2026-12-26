type params = {anchor: Nullable.t<string>, sort: HeaderDropdown.sort, view: HeaderDropdown.view}
type otherParams = {anchor: Nullable.t<string>}
type key = (string, params)
type otherKey = (string, string, otherParams)

let postThreadQueryKeyRoot = "post-thread-v2"
let createPostThreadQueryKey = (props: params): key => (postThreadQueryKeyRoot, props)

let createPostThreadOtherQueryKey = (props: otherParams): otherKey => (
  postThreadQueryKeyRoot,
  "other",
  props,
)
