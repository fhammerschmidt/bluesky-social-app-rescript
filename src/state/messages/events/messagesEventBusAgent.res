module Client = RescriptAtproto.Client
module Bus = ChatEventBus
module Constants = MessagesEventBusConstants

type logger
@module("#/logger") @scope(("Logger", "Context")) external logContext: string = "DMsAgent"
@module("#/logger") @scope("Logger") external createLogger: string => logger = "create"
@send external debug: (logger, string, 'data) => unit = "debug"
@send external logError: (logger, string, 'data) => unit = "error"
@send external logWarning: (logger, string, 'data) => unit = "warn"

@module("#/lib/strings/errors")
external isErrorMaybeAppPasswordPermissions: JsPromise.reason => bool =
  "isErrorMaybeAppPasswordPermissions"

let logger = createLogger(logContext)

type params = {cursor?: string}
type response = {cursor?: string, logs: array<unknown>}

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external getLog: Client.method<params, response> = "getLog"

@get external rawRevision: unknown => unknown = "rev"
@get external rawConvoId: unknown => unknown = "convoId"

type polling = Idle | Polling

type state = {
  id: string,
  mutable chatClient: Client.t,
  emitter: EventEmitter3.t,
  mutable status: Bus.status,
  mutable latestRev: option<string>,
  mutable pollInterval: float,
  requestedPollIntervals: Map.t<string, float>,
  mutable polling: polling,
  mutable intervalRef: option<Timer.intervalId>,
}

let emit = (state, event: Bus.event) => EventEmitter3.emit(state.emitter, "event", event)->ignore

let advanceCursor = (state, cursor) =>
  switch cursor {
  | Some(cursor) if JsValue.isTruthy(cursor) =>
    if (
      switch state.latestRev {
      | Some(current) if JsValue.isTruthy(current) => cursor > current
      | _ => true
      }
    ) {
      state.latestRev = Some(cursor)
    }
  | _ => ()
  }

let getPollInterval = (state: state) =>
  switch state.status {
  | Ready =>
    let lowest = ref(Constants.\"DEFAULT_POLL_INTERVAL")
    for value of state.requestedPollIntervals->Map.values->IteratorObject.asIterable {
      lowest := Math.min(lowest.contents, value)
    }
    lowest.contents
  | Backgrounded => Constants.\"BACKGROUND_POLL_INTERVAL"
  | _ => Constants.\"DEFAULT_POLL_INTERVAL"
  }

let stopPoll = state => state.intervalRef->Option.forEach(Timer.clearInterval)

let processEvents = (state, batch, events) => {
  for event of Array.asIterable(events) {
    if JsObject.hasProperty(event, "rev") {
      let revision = rawRevision(event)
      if typeof(revision) === #string {
        let rev = JsValue.toString(revision)
        let current = switch state.latestRev {
        | Some(current) if JsValue.isTruthy(current) => current
        | _ =>
          state.latestRev = Some(rev)
          rev
        }
        if rev > current {
          state.latestRev = Some(rev)
          batch->Array.push(event)->ignore
        }
      }
    }
  }
}

let pollPages = async (state, batch, skippedBacklog) => {
  for page in 1 to Constants.\"MAX_CATCH_UP_PAGES" {
    let {logs} = await RetryInterop.networkRetry(2.0, () =>
      Client.call(state.chatClient, getLog, {cursor: ?state.latestRev})
    )
    processEvents(state, batch, logs)
    if logs->Array.length < Constants.\"LOG_PAGE_SIZE" {
      break
    }
    if page >= Constants.\"MAX_CATCH_UP_PAGES" {
      let {?cursor} = await RetryInterop.networkRetry(2.0, () =>
        Client.call(state.chatClient, getLog, {})
      )
      advanceCursor(state, cursor)
      skippedBacklog := true
      break
    }
  }
}

let rec dispatch = (state: state, action: Bus.action) => {
  let prev = state.status
  switch (state.status, action) {
  | (Initializing, ReadyAction(_)) =>
    state.status = Ready
    resetPoll(state)
    emit(state, Connect({}))
  | (Initializing, Background(_)) =>
    state.status = Backgrounded
    resetPoll(state)
    emit(state, Connect({}))
  | (Initializing, Suspend(_)) => state.status = Suspended
  | (Initializing, Failure({payload})) =>
    state.status = Failed
    emit(state, Error({error: payload}))
  | (Ready, Background(_)) | (Suspended, Background(_)) =>
    state.status = Backgrounded
    resetPoll(state)
  | (Ready, Suspend(_)) | (Backgrounded, Suspend(_)) =>
    state.status = Suspended
    stopPoll(state)
  | (Ready | Backgrounded | Suspended, Failure({payload})) =>
    state.status = Failed
    stopPoll(state)
    emit(state, Error({error: payload}))
  | (Ready | Backgrounded, UpdatePoll(_)) => resetPoll(state)
  | (Backgrounded | Suspended, Resume(_)) =>
    state.status = Ready
    resetPoll(state)
  | (Failed, UpdatePoll(_) | Resume(_)) => recoverFromError(state)
  | _ => ()
  }
  debug(
    logger,
    `dispatch '${Bus.actionName(action)}'`,
    {"id": state.id, "prev": prev, "next": state.status},
  )
}

and recoverFromError = state => {
  debug(logger, "recoverFromError", {"hasRev": JsValue.isTruthy(state.latestRev)})
  switch state.latestRev {
  | None =>
    // Initialization never obtained a cursor; start at the current head.
    state.status = Initializing
    init(state)->ignore
  | Some(_) =>
    // Resume from the existing cursor so offline events aren't dropped.
    state.status = Ready
    resetPoll(state)
    emit(state, Connect({}))
  }
}

and init = state => {
  let run = NativeControl.createPreparedAwaitRecovery(
    state => {
      debug(logger, "init", dict{})
      state
    },
    _ => None,
    (_, _) => (),
    state => RetryInterop.networkRetry(2.0, () => Client.call(state.chatClient, getLog, {})),
    (state, response) => {
      advanceCursor(state, response.cursor)
      dispatch(state, ReadyAction({}))
    },
    (state, reason) => {
      if (
        !NetworkError.isNetworkError(JsValue.toUnknown(reason)) &&
        !isErrorMaybeAppPasswordPermissions(reason)
      ) {
        logError(logger, "init failed", {"safeMessage": JsPromise.rawMessage(reason)})
      }
      dispatch(
        state,
        Failure({
          payload: {
            exception_: reason,
            code: InitFailed,
            retry: () => dispatch(state, Resume({})),
          },
        }),
      )
    },
  )
  run(state)
}

and resetPoll = state => {
  state.pollInterval = getPollInterval(state)
  stopPoll(state)
  startPoll(state)
}

and startPoll = state => {
  if state.polling === Idle {
    poll(state)->ignore
  }
  state.intervalRef = Some(Timer.setInterval(() => {
      if state.polling === Idle {
        poll(state)->ignore
      }
    }, state.pollInterval))
}

and poll = state =>
  switch state.polling {
  | Polling => Promise.resolve()
  | Idle =>
    let batch = []
    let skippedBacklog = ref(false)
    let run = NativeControl.createAwaitFinallyGuard(
      () => state.polling = Polling,
      () => pollPages(state, batch, skippedBacklog),
      reason => {
        if (
          !NetworkError.isNetworkError(JsValue.toUnknown(reason)) &&
          !isErrorMaybeAppPasswordPermissions(reason)
        ) {
          logWarning(logger, "poll events failed", {"safeMessage": JsPromise.rawMessage(reason)})
        }
        dispatch(
          state,
          Failure({
            payload: {
              exception_: reason,
              code: PollFailed,
              retry: () => dispatch(state, Resume({})),
            },
          }),
        )
      },
      () => state.polling = Idle,
    )
    run()->Promise.thenResolve(_ => {
      // Subscribers must not be reported as a failed network poll.
      if skippedBacklog.contents || batch->Array.length > 0 {
        NativeControl.tryCatchSync(
          () => emit(state, skippedBacklog.contents ? Gap({}) : Logs({logs: batch})),
          reason =>
            logError(
              logger,
              "subscriber error handling chat events",
              {
                "safeMessage": JsPromise.errorMessage(reason),
              },
            ),
        )
      }
    })
  }

let subscribe = (state, handler: Bus.event => unit, options: Bus.subscription) => {
  let handle = event =>
    switch (event, options.convoId) {
    | (Bus.Logs({logs}), Some(id)) if JsValue.isTruthy(id) =>
      let filtered =
        logs->Array.filter(log =>
          JsObject.hasProperty(log, "convoId") && rawConvoId(log) === JsValue.toUnknown(id)
        )
      if filtered->Array.length > 0 {
        handler(Logs({logs: filtered}))
      }
    | _ => handler(event)
    }
  EventEmitter3.addListener(state.emitter, "event", handle)->ignore
  () => EventEmitter3.removeListener(state.emitter, "event", handle)->ignore
}

type config = {chatClient: Client.t}

let make = ({chatClient}: config): Bus.t => {
  let state = {
    id: Nanoid.nonSecureWithSize(3),
    chatClient,
    emitter: EventEmitter3.make(),
    status: Bus.Initializing,
    latestRev: None,
    pollInterval: Constants.\"DEFAULT_POLL_INTERVAL",
    requestedPollIntervals: Map.make(),
    polling: Idle,
    intervalRef: None,
  }
  init(state)->ignore
  {
    updateClient: chatClient => state.chatClient = chatClient,
    requestPollInterval: interval => {
      let id = Nanoid.nonSecure()
      state.requestedPollIntervals->Map.set(id, interval)
      dispatch(state, UpdatePoll({}))
      () => {
        state.requestedPollIntervals->Map.delete(id)->ignore
        dispatch(state, UpdatePoll({}))
      }
    },
    getLatestRev: () => state.latestRev,
    on: (handler, options) => subscribe(state, handler, options),
    background: () => {
      debug(logger, "background", dict{})
      dispatch(state, Background({}))
    },
    suspend: () => {
      debug(logger, "suspend", dict{})
      dispatch(state, Suspend({}))
    },
    resume: () => {
      debug(logger, "resume", dict{})
      dispatch(state, Resume({}))
    },
  }
}

// JS's constructor call returns the explicit method object. Existing TS
// consumers and the original tests can continue to construct this bus.
let \"MessagesEventBus" = make
