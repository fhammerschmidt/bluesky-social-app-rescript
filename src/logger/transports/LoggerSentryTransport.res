@module("#/logger/sentry/lib") @scope("Sentry")
external addBreadcrumb: SentryScope.breadcrumb => unit = "addBreadcrumb"

@module("#/logger/sentry/lib") @scope("Sentry")
external captureException: (JsError.t, SentryScope.captureContext) => unit = "captureException"

@module("#/logger/sentry/lib") @scope("Sentry")
external captureMessage: (string, SentryScope.captureContext) => unit = "captureMessage"

@get external breadcrumbType: LoggerTypes.metadata => Nullable.t<string> = "type"
@get external tags: LoggerTypes.metadata => Nullable.t<dict<unknown>> = "tags"
@get external fingerprint: LoggerTypes.metadata => Nullable.t<array<string>> = "fingerprint"
@get external ambient: LoggerTypes.metadata => Nullable.t<dict<unknown>> = "__metadata__"

let isExpected = SentryNetworkErrors.isExpectedSentryNetworkError
let checkedMetadataKeys = ["safeMessage", "message", "error"]

let isExpectedNetworkFailure = (message, metadata) =>
  isExpected(JsValue.toUnknown(message)) ||
  JsObject.values(metadata)->Array.some(value => JsObject.isError(value) && isExpected(value)) ||
  checkedMetadataKeys->Array.some(key =>
    JsObject.hasProperty(metadata, key) && isExpected(Dict.getUnsafe(metadata, key))
  )

let queuedMessages: array<(string, SentryScope.captureContext)> = []
let sendTimeout: ref<option<Timer.timeoutId>> = ref(None)

let queueMessage = (message, context) => {
  queuedMessages->Array.push((message, context))->ignore
  if Option.isNone(sendTimeout.contents) {
    // Defer non-critical messages so Sentry stays off the critical path.
    sendTimeout := Some(Timer.setTimeout(() => {
        sendTimeout := None
        while Array.length(queuedMessages) > 0 {
          switch queuedMessages->Array.shift {
          | Some((message, context)) => captureMessage(message, context)
          | None => ()
          }
        }
      }, 7000.))
  }
}

let sentryTransport: LoggerTypes.transport = (level, context, message, metadata, timestamp) => {
  if level !== #debug {
    let kind = breadcrumbType(metadata)
    let tags = tags(metadata)
    let fingerprint = fingerprint(metadata)
    let ambient = ambient(metadata)
    let metadata = JsObject.omitBabelRest(metadata, ["type", "tags", "fingerprint", "__metadata__"])
    // Ambient metadata is included with attached data but not scanned for failures.
    let attached = switch ambient {
    | Nullable.Value(value) =>
      let attached = dict{"__metadata__": JsValue.toUnknown(value)}
      JsObject.copyOwnEnumerableTo(attached, metadata)
      attached
    | _ => metadata
    }
    let category = context->Option.map(value => (value :> string))
    let meta = dict{"__context__": JsValue.toUnknown(category)}
    JsObject.copyOwnEnumerableTo(meta, LoggerUtil.prepareMetadata(attached))
    let mergedTags = dict{"category": JsValue.toUnknown(category)}
    JsObject.copyOwnEnumerableTo(mergedTags, tags)
    let capture: SentryScope.captureContext = {tags: mergedTags, extra: meta}
    let capture = switch fingerprint {
    | Nullable.Value(value) => {...capture, fingerprint: value}
    | _ => capture
    }
    switch message {
    | LoggerTypes.Text(message) =>
      let severity: SentryScope.severity = switch level {
      | #debug => #debug
      | #info => #info
      | #log => #log
      | #warn => #warning
      | #error => #error
      }
      addBreadcrumb({
        category,
        message,
        data: meta,
        kind: kind->Nullable.toOption->Option.filter(JsValue.isTruthy)->Option.getOr("default"),
        level: severity,
        timestamp: timestamp / 1000.,
      })

      // Keep expected-error breadcrumbs; only sending the event is filtered.
      if level === #error && !isExpectedNetworkFailure(LoggerTypes.Text(message), metadata) {
        queueMessage(message, {...capture, level: severity})
      }
    | Error(error) =>
      if !isExpectedNetworkFailure(LoggerTypes.Error(error), metadata) {
        captureException(error, capture)
      }
    }
  }
}
