type phase = [#initialization | #active]
type context = {phase: phase, matchesCurrentSnapshot?: bool, matchesPersistedSnapshot?: bool}
type state = {mutable status: option<float>, mutable reported: bool}
type scopeIdentity

@module("#/logger/sentry/lib") @scope("Sentry")
external getClient: unit => option<SentryScope.client> = "getClient"

@module("#/logger/sentry/lib") @scope("Sentry")
external withScope: (SentryScope.t => unit) => unit = "withScope"

type extras = {
  phase: phase,
  matchesCurrentSnapshot: option<bool>,
  matchesPersistedSnapshot: option<bool>,
  status: option<float>,
}

// Explicit finite projection: keep prior processors' removals/redactions,
// never ambient user, credentials, breadcrumbs, network details or contexts.
type sanitizedTags = {
  session_diagnostic: option<unknown>,
  session_phase: option<unknown>,
  platform: option<unknown>,
}

type sanitizedExtra = {
  phase: option<unknown>,
  matchesCurrentSnapshot: option<unknown>,
  matchesPersistedSnapshot: option<unknown>,
  status: option<unknown>,
}

type sanitizedUser = {ip_address: string}

type sanitizedEvent = {
  event_id: option<string>,
  timestamp: option<float>,
  platform: option<string>,
  level: option<string>,
  message: option<string>,
  fingerprint: option<array<string>>,
  release: option<string>,
  dist: option<string>,
  environment: option<string>,
  user: sanitizedUser,
  tags: sanitizedTags,
  extra: sanitizedExtra,
}

let read = (dict, key) => dict->Nullable.toOption->Option.flatMap(fields => fields->Dict.get(key))

let sanitize = (event: SentryScope.event): sanitizedEvent => {
  event_id: event.event_id,
  timestamp: event.timestamp,
  platform: event.platform,
  level: event.level,
  message: event.message,
  fingerprint: event.fingerprint,
  release: event.release,
  dist: event.dist,
  environment: event.environment,
  user: {ip_address: "0.0.0.0"},
  tags: {
    session_diagnostic: read(event.tags, "session_diagnostic"),
    session_phase: read(event.tags, "session_phase"),
    platform: read(event.tags, "platform"),
  },
  extra: {
    phase: read(event.extra, "phase"),
    matchesCurrentSnapshot: read(event.extra, "matchesCurrentSnapshot"),
    matchesPersistedSnapshot: read(event.extra, "matchesPersistedSnapshot"),
    status: read(event.extra, "status"),
  },
}

// A diagnostic binding may be registered before the actual session bundle exists.
type diagnostics = {fetch: Fetch.requestFn, bind: scopeIdentity => unit}

module ScopeKey: {
  let diagnostics: diagnostics => scopeIdentity
} = {
  external diagnostics: diagnostics => scopeIdentity = "%identity"
}

let states: WeakMap.t<scopeIdentity, state> = WeakMap.make()
let reportsSent = ref(0)

let createSessionDiagnostics = fetch => {
  let state = {status: None, reported: false}
  let diagnosticFetch = (input, init) => {
    let url = try {
      let text = switch input {
      | Fetch.String(value) => value
      | Url(url) => Url.href(url)
      | Request(request) => Fetch.requestUrl(request)
      }
      Some(Url.make(text))
    } catch {
    | _ => None
    }
    switch url {
    | Some(url) if Url.pathname(url) === "/xrpc/com.atproto.server.refreshSession" =>
      state.status = None
      fetch(input, init)->JsPromise.thenMap(response => {
        state.status = Fetch.ok(response) ? None : Some(Fetch.status(response))
        response
      })
    | _ => fetch(input, init)
    }
  }
  let diagnostics = {
    fetch: diagnosticFetch,
    bind: bundle => states->WeakMap.set(bundle, state)->ignore,
  }
  states->WeakMap.set(ScopeKey.diagnostics(diagnostics), state)->ignore
  diagnostics
}

let reportSessionFailure = (identity, context: context) =>
  try {
    switch states->WeakMap.get(identity) {
    | Some(state) if !state.reported && reportsSent.contents < 5 =>
      switch getClient() {
      | Some(client) if (client->SentryScope.getOptions).enabled !== Some(false) =>
        state.reported = true
        reportsSent := reportsSent.contents + 1
        let extra: extras = {
          phase: context.phase,
          matchesCurrentSnapshot: context.matchesCurrentSnapshot,
          matchesPersistedSnapshot: context.matchesPersistedSnapshot,
          status: state.status,
        }
        withScope(scope =>
          Timer.queueMicrotask(() =>
            try {
              SentryScope.addEventProcessor(scope, sanitize)
              SentryScope.setFingerprint(
                scope,
                ["session-authentication-lost", extra.phase :> string],
              )
              SentryScope.setTags(
                scope,
                dict{
                  "session_diagnostic": "true",
                  "session_phase": (extra.phase :> string),
                  "platform": NativeApi.Platform.os,
                },
              )
              SentryScope.setExtras(scope, extra)
              SentryScope.captureMessage(scope, "Session authentication lost", #warning)
            } catch {
            | _ => ()
            }
          )
        )
      | _ => ()
      }
    | _ => ()
    }
  } catch {
  | _ => ()
  }

let getIdentity = ScopeKey.diagnostics
