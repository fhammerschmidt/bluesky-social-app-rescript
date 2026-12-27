module Client = RescriptAtproto.Client
module CommonWeb = RescriptAtproto.CommonWeb

type resolved = {did: string, pdsUrl: Null.t<string>}
type handleInput = {handle: string}
type resolvedHandle = {did: string}

@module("#/state/session/clients")
external publicAppviewClient: unit => Client.t = "getPublicAppviewClient"

@module("#/lexicons") @scope(("com", "atproto", "identity"))
external resolveHandle: Client.method<handleInput, resolvedHandle> = "resolveHandle"

@module("#/state/queries") @scope(("STALE", "MINUTES")) external fiveMinutes: float = "FIVE"
@module("#/lib/constants") external defaultServiceUrl: string = "DEFAULT_SERVICE"
type logger
@module("#/logger") external logger: logger = "logger"
@send external debug: (logger, string, 'payload) => unit = "debug"

let \"RQKEY" = identifier => ["pds-detection", identifier]

// Lowercase and trim, then strip just one leading @. Real email addresses
// still contain @ after normalization and skip provider detection.
let normalizeIdentifier = identifier =>
  identifier->String.trim->String.toLowerCase->String.replaceRegExp(/^@/, "")

let isPlausibleHandle = normalized =>
  normalized != "" &&
  !String.includes(normalized, "@") &&
  (String.includes(normalized, ".") || String.startsWith(normalized, "did:"))

let resolveTimeout = 20_000.

type timeoutContext<'a> = {
  run: Abort.signal => promise<'a>,
  controller: Abort.controller,
  timer: Timer.timeoutId,
}

// Setup is outside the native catch; the raw rejection and finally are
// handled at the single awaited operation, before its promise settles.
let withResolveTimeout = run =>
  NativeControl.createPreparedAwaitRecoveryWithOptions(
    run => {
      let controller = Abort.make()
      let timer = Timer.setTimeout(() => Abort.abort(controller), resolveTimeout)
      {run, controller, timer}
    },
    _ => None,
    (_, ()) => (),
    context => context.run(Abort.signal(context.controller)),
    (_, value) => value,
    (context, reason) => {
      if Abort.aborted(Abort.signal(context.controller)) {
        JsExn.throw(JsError.make("Network request failed: resolution timed out"))
      } else {
        JsExn.throw(reason)
      }
    },
    {guardPreparation: true, onFinally: context => Timer.clearTimeout(context.timer)},
  )(run)

let isTransientHttpStatus = status => status >= 500. || status == 429.

// Resolve DID documents directly, without a session. Only a genuine missing
// identity is a null result; transient responses must fail login rather than
// silently select the default service.
let resolveDidDoc = async (did, signal) =>
  if did->String.startsWith("did:plc:") {
    let response = await Fetch.fetch(`https://plc.directory/${did}`, {signal: signal})
    if !Fetch.ok(response) {
      debug(
        logger,
        "pds-detection: plc.directory returned non-ok status",
        {
          "did": did,
          "status": Fetch.status(response),
        },
      )
      if isTransientHttpStatus(Fetch.status(response)) {
        JsExn.throw(
          JsError.make(
            `Network request failed: plc.directory returned ${JsValue.toString(
                Fetch.status(response),
              )}`,
          ),
        )
      }
      Null.null
    } else {
      Null.Value(CommonWeb.didDocumentFromJson(await Fetch.json(response)))
    }
  } else if did->String.startsWith("did:web:") {
    let domain = String.slice(did, ~start=8)

    // The network does not support path components in did:web.
    if domain->String.includes(":") {
      Null.null
    } else {
      let response = await Fetch.fetch(
        `https://${decodeURIComponent(domain)}/.well-known/did.json`,
        {signal: signal},
      )
      if !Fetch.ok(response) {
        debug(
          logger,
          "pds-detection: did:web .well-known returned non-ok status",
          {
            "did": did,
            "status": Fetch.status(response),
          },
        )
        if isTransientHttpStatus(Fetch.status(response)) {
          JsExn.throw(
            JsError.make(
              `Network request failed: did:web .well-known returned ${JsValue.toString(
                  Fetch.status(response),
                )}`,
            ),
          )
        }
        Null.null
      } else {
        Null.Value(CommonWeb.didDocumentFromJson(await Fetch.json(response)))
      }
    }
  } else {
    debug(logger, "pds-detection: unsupported DID method", {"did": did})
    Null.null
  }

type resolutionContext = {norm: string, client: Client.t, mutable did: string}

// Resolve against the public appview and preserve raw transient failures.
// Both optional handle resolution and DID resolution are inside the catch.
let resolvePdsForIdentifier = NativeControl.createPreparedAwaitRecoveryWithOptions(
  identifier => {
    let norm = normalizeIdentifier(identifier)
    {norm, client: publicAppviewClient(), did: norm}
  },
  context =>
    context.norm->String.startsWith("did:")
      ? None
      : Some(
          () =>
            withResolveTimeout(signal =>
              Client.callWithSignal(
                context.client,
                resolveHandle,
                {handle: context.norm},
                {signal: signal},
              )
            ),
        ),
  (context, data: resolvedHandle) => context.did = data.did,
  context => {
    debug(
      logger,
      "pds-detection: resolved identifier to DID",
      {
        "identifier": context.norm,
        "did": context.did,
      },
    )
    withResolveTimeout(signal => resolveDidDoc(context.did, signal))
  },
  (context, doc) => {
    let foundDoc = JsValue.isTruthy(doc)
    debug(logger, "pds-detection: resolved DID doc", {"did": context.did, "foundDoc": foundDoc})
    switch doc {
    | Null.Value(doc) if foundDoc =>
      let pds = switch CommonWeb.getPdsEndpoint(doc) {
      | Some(url) => Null.Value(url)
      | None => Null.null
      }
      debug(logger, "pds-detection: got PDS endpoint", {"did": context.did, "pds": pds})
      Null.Value({did: context.did, pdsUrl: pds})
    | _ => Null.null
    }
  },
  (context, reason) => {
    debug(
      logger,
      "pds-detection: resolution failed",
      {
        "identifier": context.norm,
        "error": JsPromise.stringify(reason),
        "isNetworkError": NetworkError.isNetworkError(JsValue.toUnknown(reason)),
      },
    )
    if NetworkError.isNetworkError(JsValue.toUnknown(reason)) {
      JsExn.throw(reason)
    } else {
      Null.null
    }
  },
  {guardPreparation: true},
)

@tag("status")
type state =
  | @as("idle") Idle({})
  | @as("email") Email({})
  | @as("detecting") Detecting({})
  | @as("detected") Detected({pdsUrl: string})
  | @as("unresolved") Unresolved({})
  | @as("error") Error({})
  | @as("overridden") Overridden({pdsUrl: string})

type props = {identifier: string, defaultService?: string}
type serviceResult = {service: string, did: Null.t<string>}

type hostingProvider = {
  state: state,
  service: string,
  override: string => unit,
  clearOverride: unit => unit,
  resolveService: string => promise<serviceResult>,
}

let useHostingProvider = ({identifier, ?defaultService}: props): hostingProvider => {
  let defaultService = defaultService->Option.getOr(defaultServiceUrl)
  let queryClient = ReactQuery.useQueryClient()
  let (override, setOverride) = ReactState.useNullStringState(Null.null)
  let normalized = normalizeIdentifier(identifier)
  let isEmail = normalized->String.includes("@")
  let plausible = isPlausibleHandle(normalized)
  let debounced = TopicPickerUi.useDebouncedValue(normalized, 500.)
  let query = ReactQuery.useEnabledNullableStaleQuery({
    enabled: plausible && normalized == debounced,
    queryKey: \"RQKEY"(debounced),
    queryFn: () => resolvePdsForIdentifier(debounced),
    staleTime: fiveMinutes,
  })

  let state = switch override {
  | Null.Value(pdsUrl) => Overridden({pdsUrl: pdsUrl})
  | Null if isEmail => Email({})
  | Null if !plausible => Idle({})
  | Null if normalized != debounced || query.isPending || query.isFetching => Detecting({})
  | Null if query.isError && NetworkError.isNetworkError(JsValue.toUnknown(query.error)) =>
    Error({})
  | Null if query.isError => Unresolved({})
  | Null =>
    switch query.data {
    | Nullable.Value({pdsUrl: Null.Value(pdsUrl)}) => Detected({pdsUrl: pdsUrl})
    | _ => Unresolved({})
    }
  }

  let service = switch state {
  | Overridden({pdsUrl}) | Detected({pdsUrl}) => pdsUrl
  | _ => defaultService
  }

  {
    state,
    service,
    override: url => setOverride(Null.Value(url)),
    clearOverride: () => setOverride(Null.null),
    resolveService: async currentIdentifier =>
      switch override {
      | Null.Value(service) => {service, did: Null.null}
      | Null =>
        let norm = normalizeIdentifier(currentIdentifier)
        if !isPlausibleHandle(norm) {
          {service: defaultService, did: Null.null}
        } else {
          // Reuse an in-flight query for the current (not debounced) identifier.
          // Network rejections propagate; genuine absence chooses the default.
          let resolved = await ReactQuery.ensureStaleQueryData(
            queryClient,
            {
              queryKey: \"RQKEY"(norm),
              queryFn: () => resolvePdsForIdentifier(norm),
              staleTime: fiveMinutes,
            },
          )
          switch resolved {
          | Null.Value({did, pdsUrl}) => {
              service: pdsUrl->Null.toOption->Option.getOr(defaultService),
              did: Null.Value(did),
            }
          | Null => {service: defaultService, did: Null.null}
          }
        }
      },
  }
}
