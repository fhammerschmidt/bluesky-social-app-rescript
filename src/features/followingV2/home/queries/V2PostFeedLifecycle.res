module Types = V2PostFeedTypes
module Cache = V2PostFeedCache

type reasonLog = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, reasonLog) => unit = "error"

type refreshState = Idle | Refreshing | Failed(JsError.t)

type refreshResult = {
  refresh: unit => promise<option<Types.rawPage>>,
  error: option<JsError.t>,
  isRefreshing: bool,
  isPending: unit => bool,
}

type refreshContext = {before: option<Types.rawData>, wrote: ref<bool>}

let usePostFeedRefresh = (feedDesc, params) => {
  let client = ReactQuery.useQueryClient()
  let {fetchPage} = V2PostFeedApi.usePostFeedFetcher(feedDesc)
  let key = Types.key(feedDesc, params)
  let (state, setState) = React.useState(() => Idle)
  let pending = React.useRef(None)
  // Two native awaits and a raw catch/finally, preserving the original joined
  // promise and allowing a late response to lose the compare-and-swap.
  let refreshFromTop = NativeControl.createAwaitTransformGuard(
    _ => {
      let before = Cache.data(client, key)
      setState(_ => Refreshing)
      {before, wrote: ref(false)}
    },
    _ => fetchPage(None, None),
    (context, page) => {
      pending: Cache.commit(
        client,
        key,
        context.before,
        (_): Types.rawData => {
          Types.pages: [page],
          pageParams: [None],
        },
        1,
        Some(() => context.wrote := true),
      ),
      value: page,
    },
    (context, page) => context.wrote.contents ? Some(page) : None,
    (context, reason) => {
      if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
        logError("Failed to refresh posts feed", {safeMessage: reason})
      }
      if !Cache.isReplaced(client, key, context.before, 1) {
        let error = switch reason {
        | JsPromise.Error(error) => error
        | _ => JsError.make(JsPromise.stringify(reason))
        }
        setState(_ => Failed(error))
      }
      None
    },
    _ => {
      pending.current = None
      setState(current =>
        switch current {
        | Refreshing => Idle
        | _ => current
        }
      )
    },
  )
  let refresh = () => {
    let status = ReactQuery.FetchState.get(client, key)->Option.map(state => state.status)
    switch status {
    | None | Some(#pending) => Promise.resolve(None)
    | _ =>
      switch pending.current {
      | Some(pending) => pending
      | None =>
        let started = refreshFromTop()
        pending.current = Some(started)
        started
      }
    }
  }

  (
    {
      refresh,
      error: switch state {
      | Failed(error) => Some(error)
      | _ => None
      },
      isRefreshing: switch state {
      | Refreshing => true
      | _ => false
      },
      isPending: () => pending.current !== None,
    }: refreshResult
  )
}

type gapFillOutcome = [#filled | #failed | #superseded]
type gapContext = {before: Types.rawData, index: int, cursor: string, wrote: ref<bool>}

let usePostFeedGapFill = (feedDesc, params) => {
  let client = ReactQuery.useQueryClient()
  let {fetchPage} = V2PostFeedApi.usePostFeedFetcher(feedDesc)
  let key = Types.key(feedDesc, params)
  let fill = NativeControl.createAwaitTransformGuard(
    context => context,
    (context: gapContext) => fetchPage(Some({Types.cursor: context.cursor}), None),
    (context, page) => {
      pending: Cache.commit(
        client,
        key,
        Some(context.before),
        data => {
          let data = data->Option.getOr(context.before)
          {
            Types.pages: Array.concat(
              data.pages->Array.slice(~start=0, ~end=context.index + 1),
              [page],
            ),
            pageParams: Array.concat(
              data.pageParams->Array.slice(~start=0, ~end=context.index + 1),
              [Some({Types.cursor: context.cursor})],
            ),
          }
        },
        context.index + 1,
        Some(() => context.wrote := true),
      ),
      value: (),
    },
    (context, _) => context.wrote.contents ? #filled : #superseded,
    (_, reason) => {
      if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
        logError("Failed to fetch posts missing from a feed", {safeMessage: reason})
      }
      #failed
    },
    _ => (),
  )
  cursor =>
    switch Cache.data(client, key) {
    | Some(before) =>
      let index = before.pages->Array.findIndex(page => page.cursor === Some(cursor))
      if Cache.gapBelow(before.pages, index) === Some(#"open") {
        fill({before, index, cursor, wrote: ref(false)})
      } else {
        Promise.resolve(#superseded)
      }
    | None => Promise.resolve(#superseded)
    }
}

// Native async returns either immediately or adopts the commit promise.
@unboxed type settleReturn = Immediate(bool) | Pending(JsPromise.nativePromise<bool>)
external nativePromise: promise<bool> => JsPromise.nativePromise<bool> = "%identity"

external adoptSettle: (option<Types.rawData> => promise<settleReturn>) => option<
  Types.rawData,
> => promise<bool> = "%identity"

let usePostFeedSettle = (feedDesc, params) => {
  let client = ReactQuery.useQueryClient()
  let key = Types.key(feedDesc, params)
  adoptSettle(async before =>
    switch before {
    | None => Immediate(false)
    | Some(before) =>
      let index =
        before.pages->Array.findIndexWithIndex((_, index) =>
          Cache.gapBelow(before.pages, index) === Some(#"open")
        )
      if index === -1 {
        Immediate(false)
      } else {
        Pending(
          nativePromise(
            Cache.commit(
              client,
              key,
              Some(before),
              data => {
                let data = data->Option.getOr(before)
                {
                  Types.pages: data.pages->Array.slice(~start=0, ~end=index + 1),
                  pageParams: data.pageParams->Array.slice(~start=0, ~end=index + 1),
                }
              },
              index + 2,
              None,
            ),
          ),
        )
      }
    }
  )
}
