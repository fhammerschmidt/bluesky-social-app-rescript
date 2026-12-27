module Types = V2PostFeedTypes
module Cache = V2PostFeedCache

type trigger = [#restore | #focus | #return | #interval]
type checkTrigger = [#focus | #return | #interval]

type props = {
  enabled: bool,
  topFetchedAt: option<float>,
  listAtRest: unit => promise<unit>,
  isRefreshing: unit => bool,
}

type target = Above(string) | Replacing({since: string, staged: Cache.stagedPage})

type result = {
  run: trigger => option<promise<option<Types.rawPage>>>,
  check: checkTrigger => option<promise<option<Types.rawPage>>>,
  isOwed: unit => bool,
  staged: option<Cache.stagedPage>,
  markRead: unit => unit,
  onBeginDrag: unit => unit,
  onPageSeen: float => unit,
}

type reasonLog = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logError: (string, reasonLog) => unit = "error"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

// Native await also accepts undefined when a concurrent replacement leaves
// no range to fetch; preserve that return and the optional page result.
external awaitableRun: option<promise<option<Types.rawPage>>> => promise<option<Types.rawPage>> =
  "%identity"

let prependLimit = 100.

let usePostFeedPrepend = (feedDesc, params, props: props) => {
  let client = ReactQuery.useQueryClient()
  let {createFeedApi, fetchPage} = V2PostFeedApi.usePostFeedFetcher(feedDesc)
  let key = Types.key(feedDesc, params)
  let pending = React.useRef(None)
  let isOffering = React.useRef(false)
  let hasStarted = React.useRef(false)
  let stagedRef = React.useRef(None)
  let (staged, setStagedState) = ReactState.useOptionalDataState(None)
  let setStaged = next => {
    stagedRef.current = next
    setStagedState(next)
  }
  let draggedStaged = React.useRef(None)
  let isTopRestored = Cache.isRestored(props.topFetchedAt)
  let getData = () => Cache.data(client, key)

  let fullStaged = (data: Types.rawData) =>
    switch stagedRef.current {
    | Some(current)
      if current.Cache.isFull && Cache.stagedSince(data.pages, Some(current)) !== None =>
      Some(current)
    | _ => None
    }

  let targetOf = (data: Types.rawData) =>
    switch (stagedRef.current, Cache.stagedSince(data.pages, stagedRef.current)) {
    | (Some(current), Some(since)) =>
      current.isFull ? None : Some(Replacing({since, staged: current}))
    | _ =>
      data.pages
      ->Array.get(0)
      ->Option.flatMap(top => top.startCursor)
      ->Option.map(since => Above(since))
    }

  let isOwed = () => {
    let top = getData()->Option.flatMap(data => data.pages->Array.get(0))
    pending.current !== None ||
      (!hasStarted.current &&
      Cache.isRestored(top->Option.map(top => top.fetchedAt)) &&
      top->Option.flatMap(top => top.startCursor) !== None)
  }

  let prepend = async (before: Types.rawData, target) => {
    let (since, replacing) = switch target {
    | Above(since) => (since, None)
    | Replacing({since, staged}) => (since, Some(staged))
    }
    let page = await fetchPage(None, Some({since, limit: prependLimit}))
    let? Some(cursor) = page.cursor
    if page.feed->Array.length === 0 {
      None
    } else {
      let isFull = cursor !== since
      switch replacing {
      | Some(replacing) if isFull =>
        // A full replacement could remove already staged rows. Keep them.
        switch stagedRef.current {
        | Some(current) if current.fetchedAt === replacing.fetchedAt =>
          setStaged(Some({...current, isFull: true}))
        | _ => ()
        }
        None
      | _ =>
        await props.listAtRest()
        let wasStaged = stagedRef.current
        let replacedWhileWaiting = switch replacing {
        | Some(replacing) =>
          wasStaged->Option.map(page => page.fetchedAt) !== Some(replacing.fetchedAt)
        | None => false
        }
        if props.isRefreshing() || replacedWhileWaiting {
          None
        } else {
          let count = replacing !== None ? 1 : 0
          let wrote = await Cache.commit(
            client,
            key,
            Some(before),
            data => {
              let data = data->Option.getOr(before)
              {
                Types.pages: Array.concat([page], data.pages->Array.slice(~start=count)),
                pageParams: Array.concat(
                  [None, Some({Types.cursor: cursor})],
                  data.pageParams->Array.slice(~start=count + 1),
                ),
              }
            },
            count + 1,
            None,
          )
          if wrote {
            setStaged(
              Some({
                Cache.fetchedAt: page.fetchedAt,
                offered: isOffering.current ||
                (replacing !== None &&
                  wasStaged->Option.map(page => page.offered)->Option.getOr(false)),
                isFull,
              }),
            )
            Some(page)
          } else {
            None
          }
        }
      }
    }
  }

  let run = (trigger: trigger) => {
    let offered = trigger === #restore || trigger === #return
    switch pending.current {
    | Some(pending) =>
      if offered {
        isOffering.current = true
      }
      Some(pending)
    | None =>
      let? Some(before) = getData()
      let? Some(target) = targetOf(before)
      hasStarted.current = true
      isOffering.current = offered
      let prepending = prepend(before, target)->JsPromise.finallyDo(() => pending.current = None)
      pending.current = Some(prepending)
      Some(prepending)
    }
  }

  let offerStaged = () =>
    switch (stagedRef.current, getData()) {
    | (Some(current), Some(data))
      if !current.offered && Cache.stagedSince(data.pages, Some(current)) !== None =>
      setStaged(Some({...current, offered: true}))
    | _ => ()
    }

  let check = (trigger: checkTrigger) => {
    if isOwed() {
      run(pending.current !== None ? (trigger :> trigger) : #restore)->Option.map(p =>
        p->JsPromise.thenMap(_ => None)
      )
    } else {
      let? Some(before) = getData()
      let? Some(top) = before.pages->Array.get(0)
      if fullStaged(before) !== None {
        if trigger === #return {
          offerStaged()
        }
        Some(Promise.resolve(None))
      } else if targetOf(before) === None {
        None
      } else {
        let page = ref(None)
        // The raw rejection must escape; a return check still offers staged
        // rows in finally when no new page was written.
        let checkTop = NativeControl.createPreparedAwaitRecoveryWithOptions(
          _ => (),
          _ => None,
          (_, ()) => (),
          async _ => {
            switch await Types.peekLatest(createFeedApi(), {source: top.source}) {
            | Some(latest)
              if JsValue.isTruthy(latest) &&
              !Cache.isSameFeedItem(latest, top.feed->Array.get(0)) =>
              let result = await awaitableRun(run(trigger :> trigger))
              page := result
              result
            | _ => None
            }
          },
          (_, result) => result,
          (_, reason) => JsExn.throw(reason),
          {
            guardPreparation: false,
            onFinally: _ =>
              if trigger === #return && page.contents === None {
                offerStaged()
              },
          },
        )
        Some(checkTop())
      }
    }
  }

  let markRead = () =>
    if stagedRef.current !== None {
      setStaged(None)
    }
  // useEffectEvent still has different behavior through memoized PostFeed.
  let onRestoredTop = useNonReactiveCallback(() => {
    if !hasStarted.current && isOwed() {
      run(#restore)->Option.forEach(pending =>
        pending
        ->JsPromise.catchRaw(
          reason => {
            if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
              logError("Failed to fetch posts newer than a restored feed", {safeMessage: reason})
            }
          },
        )
        ->ignore
      )
    }
  })
  React.useEffect3(() => {
    if props.enabled && isTopRestored {
      onRestoredTop()
    }
    None
  }, (props.enabled, isTopRestored, onRestoredTop))

  (
    {
      run,
      check,
      isOwed,
      staged,
      markRead,
      onBeginDrag: () =>
        draggedStaged.current = stagedRef.current->Option.map(page => page.fetchedAt),
      onPageSeen: fetchedAt =>
        if (
          stagedRef.current->Option.map(page => page.fetchedAt) === Some(fetchedAt) &&
            draggedStaged.current === Some(fetchedAt)
        ) {
          markRead()
        },
    }: result
  )
}
