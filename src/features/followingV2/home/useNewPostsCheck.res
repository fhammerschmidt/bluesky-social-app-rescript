// One view's check clock, independent from other views.
type trigger = V2PostFeedPrepend.checkTrigger
type outcome = Nothing | Found | Failed
type checkStatus<'a> = Unhandled | Finished(option<'a>) | Rejected
type lastCheck = {at: float, top: float, outcome: outcome}

type props<'a> = {
  topFetchedAt: option<float>,
  isEmpty: bool,
  isActive: bool,
  isBusy: bool,
  interval?: float,
  check: trigger => promise<Nullable.t<'a>>,
  onFound: ('a, trigger) => unit,
}

let focusCheckAfter = 60_000.
let returnStaleAfter = 120_000.
let \"FOCUS_CHECK_AFTER" = focusCheckAfter
let \"RETURN_STALE_AFTER" = returnStaleAfter

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

type reasonLog = {safeMessage: JsPromise.reason}
@module("#/logger") @scope("logger") external logWarning: (string, reasonLog) => unit = "warn"

let useNewPostsCheck = (
  {topFetchedAt, isEmpty, isActive, isBusy, ?interval, check, onFound}: props<'a>,
) => {
  let (last, setLast) = ReactState.useOptionalDispatchState()
  let checking = React.useRef(None)
  let (returnId, setReturnId) = ReactState.useEmptyFloatState()
  let judgedReturnId = React.useRef(None)
  let appState = AppState.useAppState()

  let lastOfTop = last->Option.filter(last => Some(last.top) === topFetchedAt)
  let clock = Math.max(
    topFetchedAt->Option.getOr(0.),
    switch lastOfTop {
    | Some({at, outcome: Nothing | Found}) => at
    | _ => 0.
    },
  )
  let intervalDueAt = switch (interval, lastOfTop) {
  | (Some(interval), lastOfTop)
    if isActive && !isBusy && appState === Nullable.make(#active) && topFetchedAt !== None =>
    switch lastOfTop {
    | Some({outcome: Found}) => None
    | _ => Some(Math.max(clock, last->Option.map(last => last.at)->Option.getOr(0.)) + interval)
    }
  | _ => None
  }

  // This callback observes the latest committed page even when a check of the
  // previous top is in flight.
  let settle = useNonReactiveCallback((lastCheck: lastCheck, found, trigger) => {
    ReactState.dispatchValue(setLast)(Some(lastCheck))
    switch found {
    | Some(result) if Some(lastCheck.top) === topFetchedAt => onFound(result, trigger)
    | _ => ()
    }
  })
  // One native await. The cleanup only runs after the check or its error
  // handler completes normally, matching the original post-catch settlement.
  let run = useNonReactiveCallback(
    NativeControl.createSelectedAwaitFinallyGuard(trigger =>
      switch topFetchedAt {
      | Some(top)
        if isActive &&
        !isBusy &&
        checking.current !== Some(top) &&
        AppState.getCurrentState() === Nullable.make(#active) =>
        checking.current = Some(top)
        let at = Date.now()
        let status = ref(Unhandled)
        Some({
          start: () => check(trigger),
          onSuccess: result =>
            status := Finished(JsValue.isTruthy(result) ? result->Nullable.toOption : None),
          onFailure: reason => {
            if !NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
              logWarning("Failed to check for new posts", {safeMessage: reason})
            }
            status := Rejected
          },
          onFinally: () =>
            switch status.contents {
            | Unhandled => ()
            | status =>
              if checking.current === Some(top) {
                checking.current = None
              }
              switch status {
              | Finished(Some(value)) => settle({at, top, outcome: Found}, Some(value), trigger)
              | Finished(None) => settle({at, top, outcome: Nothing}, None, trigger)
              | Rejected => settle({at, top, outcome: Failed}, None, trigger)
              | Unhandled => ()
              }
            },
        })
      | _ => None
      }
    ),
  )
  let onBecomeActive = useNonReactiveCallback(() => {
    if isEmpty || Date.now() - clock >= focusCheckAfter {
      run(#focus)->ignore
    }
  })
  React.useEffect2(() => {
    if isActive {
      onBecomeActive()
    }
    None
  }, (isActive, onBecomeActive))

  AppState.useOnAppReturnedFromBackground(appReturn => {
    if isActive {
      setReturnId(appReturn.id)
    }
  })
  let judgeReturn = useNonReactiveCallback(() => {
    let isChecking = topFetchedAt !== None && checking.current === topFetchedAt
    if returnId !== judgedReturnId.current && !isBusy && !isChecking {
      judgedReturnId.current = returnId
      if Date.now() - clock >= returnStaleAfter {
        run(#return)->ignore
      }
    }
  })
  React.useEffect4(() => {
    judgeReturn()
    None
  }, (returnId, isBusy, last, judgeReturn))
  React.useEffect2(() =>
    switch intervalDueAt {
    | None => None
    | Some(dueAt) =>
      let timeout = Timer.setTimeout(() => run(#interval)->ignore, Math.max(0., dueAt - Date.now()))
      Some(() => Timer.clearTimeout(timeout))
    }
  , (intervalDueAt, run))
}
