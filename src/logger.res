type options = {
  level?: LoggerTypes.level,
  context?: LoggerTypes.context,
  contextFilter?: string,
  metadata?: LoggerTypes.metadata,
}

type t = {
  mutable level: LoggerTypes.level,
  mutable context: option<LoggerTypes.context>,
  mutable contextFilter: string,
  mutable ambientMetadata: LoggerTypes.metadata,
  debug: 'metadata. (string, option<'metadata>) => unit,
  info: 'metadata. (string, option<'metadata>) => unit,
  log: 'metadata. (string, option<'metadata>) => unit,
  warn: 'metadata. (string, option<'metadata>) => unit,
  error: 'metadata. (LoggerTypes.message, option<'metadata>) => unit,
  addTransport: LoggerTypes.transport => unit => unit,
}

@module("#/env") external env: string = "ENV"

@module("#/logger/transports/console")
external consoleTransport: (
  LoggerTypes.level,
  option<LoggerTypes.context>,
  LoggerTypes.message,
  LoggerTypes.metadata,
  float,
) => unit = "consoleTransport"

@module("#/logger/transports/sentry")
external sentryTransport: option<LoggerTypes.transport> = "sentryTransport"

let defaultTransports = switch env {
| "production" =>
  [sentryTransport]->Array.filterMap(value => value->Option.filter(JsValue.isTruthy))
| "test" => []
| _ => [consoleTransport]
}

let make = (options: option<options>): t => {
  let options = options->Option.getOr({})
  let contextFilter = options.contextFilter->Option.filter(JsValue.isTruthy)->Option.getOr("")
  let regexes =
    contextFilter
    ->String.split(",")
    ->Array.map(filter =>
      RegExp.fromString(
        filter->String.replaceRegExp(/[^\w:*-]/, "")->String.replaceRegExp(/\*/g, ".*"),
      )
    )
  let transports: array<LoggerTypes.transport> = []
  let dispatch = (logger: t, level: LoggerTypes.level, message: LoggerTypes.message, metadata) => {
    let suppressed =
      level === #debug &&
      logger.contextFilter !== "" &&
      switch logger.context {
      | Some(context) if JsValue.isTruthy(context) =>
        !(regexes->Array.some(regex => RegExp.test(regex, context :> string)))
      | _ => false
      }
    if !suppressed {
      let timestamp = Date.now()
      let meta = dict{"__metadata__": JsValue.toUnknown(logger.ambientMetadata)}
      metadata->Option.forEach(source => JsObject.copyOwnEnumerableTo(meta, source))
      LogDump.add({
        id: Nanoid.nonSecure(),
        timestamp,
        level,
        context: logger.context,
        message,
        metadata: meta,
      })
      let enabled = LoggerUtil.enabledLogLevels->Dict.getUnsafe(logger.level :> string)
      if enabled->Array.includes(level) {
        for transport of Array.asIterable(transports) {
          transport(level, logger.context, message, meta, timestamp)
        }
      }
    }
  }
  let rec logger: t = {
    level: contextFilter !== ""
      ? #debug
      : options.level->Option.filter(JsValue.isTruthy)->Option.getOr(#info),
    context: options.context,
    contextFilter,
    ambientMetadata: options.metadata->Option.getOr(dict{}),
    debug: (message, metadata) => dispatch(logger, #debug, LoggerTypes.Text(message), metadata),
    info: (message, metadata) => dispatch(logger, #info, LoggerTypes.Text(message), metadata),
    log: (message, metadata) => dispatch(logger, #log, LoggerTypes.Text(message), metadata),
    warn: (message, metadata) => dispatch(logger, #warn, LoggerTypes.Text(message), metadata),
    error: (message, metadata) => dispatch(logger, #error, message, metadata),
    addTransport: transport => {
      transports->Array.push(transport)->ignore
      () =>
        JsArray.spliceRemoveAt(
          transports,
          transports->Array.indexOf(transport)->Int.toFloat,
          1.,
        )->ignore
    },
  }
  logger
}

@val @scope(("process", "env"))
external envLevel: option<LoggerTypes.level> = "EXPO_PUBLIC_LOG_LEVEL"

@val @scope(("process", "env")) external envDebug: option<string> = "EXPO_PUBLIC_LOG_DEBUG"

let create = (context, metadata) => {
  let logger = make(Some({level: ?envLevel, ?context, contextFilter: ?envDebug, ?metadata}))
  for transport of Array.asIterable(defaultTransports) {
    logger.addTransport(transport)->ignore
  }
  logger
}

// The transitional TypeScript constructor and its static entry points share
// these same typed implementation functions. No prototype consumers exist.
@set external setLevel: (option<options> => t, dict<LoggerTypes.level>) => unit = "Level"
@set external setContext: (option<options> => t, dict<LoggerTypes.context>) => unit = "Context"

@set
external setCreate: (
  option<options> => t,
  (option<LoggerTypes.context>, option<LoggerTypes.metadata>) => t,
) => unit = "create"

setLevel(make, LoggerTypes.\"LogLevel")
setContext(make, LoggerTypes.\"LogContext")
setCreate(make, create)
let \"Logger" = make
let logger = create(Some(#logger), None)
