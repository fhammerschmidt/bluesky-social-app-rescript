type t = {
  postThreadQueryKey: ThreadQueryKeys.key,
  postThreadOtherQueryKey: ThreadQueryKeys.otherKey,
}

// The thread context contains only static query metadata, not tracked UI state.
let postThreadContext = React.createContext((Nullable.undefined: Nullable.t<t>))

let usePostThreadContext = () => React.useContext(postThreadContext)

type props = {children: React.element, context: Nullable.t<t>}
@get external children: props => React.element = "children"
@get external context: props => Nullable.t<t> = "context"

let \"PostThreadContextProvider" = React.component(@directive("'use memo'") props => {
  let children = children(props)
  let context = context(props)
  React.jsx(postThreadContext->React.Context.provider, {value: context, children})
})

let make = \"PostThreadContextProvider"
