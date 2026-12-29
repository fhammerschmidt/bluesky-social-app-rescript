type state = {uris: Set.t<string>, recentlyUnhiddenUris: Set.t<string>}
type api = {addHiddenReplyUri: string => unit, removeHiddenReplyUri: string => unit}

let stateContext = React.createContext({uris: Set.make(), recentlyUnhiddenUris: Set.make()})
ReactState.setContextDisplayName(stateContext, "ThreadgateHiddenRepliesStateContext")
let apiContext = React.createContext({addHiddenReplyUri: _ => (), removeHiddenReplyUri: _ => ()})
ReactState.setContextDisplayName(apiContext, "ThreadgateHiddenRepliesApiContext")

type props = {children: React.element}
@get external rawChildren: props => React.element = "children"

let \"Provider" = React.component(@directive("'use no memo'") (props: props) => {
  let children = rawChildren(props)
  let hiddenState = ReactState.useSetUpdaterState(React.useMemo0(() => Set.make()))
  let uris = JsArray.pairFirst(hiddenState)
  let setHiddenReplyUris = JsArray.pairSecond(hiddenState)
  let unhiddenState = ReactState.useSetUpdaterState(React.useMemo0(() => Set.make()))
  let recentlyUnhiddenUris = JsArray.pairFirst(unhiddenState)
  let setRecentlyUnhiddenUris = JsArray.pairSecond(unhiddenState)

  let stateCtx = React.useMemo2(() => {uris, recentlyUnhiddenUris}, (uris, recentlyUnhiddenUris))
  let apiCtx = React.useMemo0(() => {
    addHiddenReplyUri: uri => {
      setHiddenReplyUris(prev => JsSet.copy(JsSet.addReturningSet(prev, uri)))
      setRecentlyUnhiddenUris(
        prev => {
          prev->Set.delete(uri)->ignore
          JsSet.copy(prev)
        },
      )
    },
    removeHiddenReplyUri: uri => {
      setHiddenReplyUris(
        prev => {
          prev->Set.delete(uri)->ignore
          JsSet.copy(prev)
        },
      )
      setRecentlyUnhiddenUris(prev => JsSet.copy(JsSet.addReturningSet(prev, uri)))
    },
  })

  React.useMemo2(() =>
    React.jsx(
      apiContext->React.Context.provider,
      {
        value: apiCtx,
        children: React.jsx(stateContext->React.Context.provider, {value: stateCtx, children}),
      },
    )
  , (children, stateCtx))
})

let useThreadgateHiddenReplyUris = () => React.useContext(stateContext)
let useThreadgateHiddenReplyUrisAPI = () => React.useContext(apiContext)

@get external stateUris: state => Set.t<string> = "uris"
@get external stateRecentlyUnhidden: state => Set.t<string> = "recentlyUnhiddenUris"

@send external addHiddenReplyUri: (api, string) => unknown = "addHiddenReplyUri"
@send external removeHiddenReplyUri: (api, string) => unknown = "removeHiddenReplyUri"

type mergeProps = {threadgateRecord: Nullable.t<ThreadgatePolicy.record>}
@get external rawRecord: mergeProps => Nullable.t<ThreadgatePolicy.record> = "threadgateRecord"

let rawHiddenReplies = record =>
  switch record {
  | Nullable.Value(record) => ThreadgatePolicy.recordHiddenReplies(record)
  | _ => None
  }

let hiddenOrEmpty = hidden => JsValue.isTruthy(hidden) ? Option.getUnsafe(hidden) : []

let collect = (hidden, uris) => {
  let combined = []
  for uri of Array.asIterable(hidden) {
    combined->Array.push(uri)->ignore
  }
  for uri of Set.asIterable(uris) {
    combined->Array.push(uri)->ignore
  }
  combined
}

let withoutRecentlyUnhidden = (combined, recentlyUnhiddenUris) => {
  let result = Set.fromArray(combined)
  for uri of Set.asIterable(recentlyUnhiddenUris) {
    result->Set.delete(uri)->ignore
  }
  result
}

let useMergedThreadgateHiddenReplies =
  @directive("'use no memo'") (props: mergeProps) => {
    let record = rawRecord(props)
    let state = useThreadgateHiddenReplyUris()
    let uris = stateUris(state)
    let recentlyUnhiddenUris = stateRecentlyUnhidden(state)
    let hidden = rawHiddenReplies(record)
    // The original production compiler caches these three stages separately.
    // An unrelated record identity change must not rebuild the merged set.
    let hidden = React.useMemo1(() => hiddenOrEmpty(hidden), [hidden])
    let combined = React.useMemo2(() => collect(hidden, uris), (hidden, uris))
    React.useMemo2(
      () => withoutRecentlyUnhidden(combined, recentlyUnhiddenUris),
      (combined, recentlyUnhiddenUris),
    )
  }

let useMergeThreadgateHiddenReplies = () => {
  let state = useThreadgateHiddenReplyUris()
  let uris = stateUris(state)
  let recentlyUnhiddenUris = stateRecentlyUnhidden(state)
  React.useCallback2(
    record =>
      withoutRecentlyUnhidden(
        collect(hiddenOrEmpty(rawHiddenReplies(record)), uris),
        recentlyUnhiddenUris,
      ),
    (uris, recentlyUnhiddenUris),
  )
}

let make = \"Provider"
