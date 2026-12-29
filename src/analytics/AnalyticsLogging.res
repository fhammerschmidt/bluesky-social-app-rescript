type nativeLogger
@module("#/logger") @scope("Logger") external create: (string, 'metadata) => nativeLogger = "create"
@module("#/logger") @scope(("Logger", "Context")) external defaultContext: string = "Default"
@module("#/logger") @scope("Logger") external contexts: dict<string> = "Context"
@set external setAmbientMetadata: (nativeLogger, dict<unknown>) => unit = "ambientMetadata"
@get external metadataDeviceId: 'metadata => Nullable.t<string> = "deviceId"
@send external debug: (nativeLogger, string, option<'metadata>) => unit = "debug"
@send external info: (nativeLogger, string, option<'metadata>) => unit = "info"
@send external log: (nativeLogger, string, option<'metadata>) => unit = "log"
@send external warn: (nativeLogger, string, option<'metadata>) => unit = "warn"
@unboxed type message = Text(string) | Error(JsError.t)
@send external error: (nativeLogger, message, option<'metadata>) => unit = "error"

type rec t = {
  debug: 'metadata. (string, option<'metadata>) => unit,
  info: 'metadata. (string, option<'metadata>) => unit,
  log: 'metadata. (string, option<'metadata>) => unit,
  warn: 'metadata. (string, option<'metadata>) => unit,
  error: 'metadata. (message, option<'metadata>) => unit,
  useChild: string => t,
  @as("Context") context: dict<string>,
}

let deviceId = () => Identifiers.getDeviceId()->Nullable.toOption->Option.getOr("unknown")

let rec createLogger = (context, metadata): t => {
  let logger = create(context, metadata)
  let currentLogger = () => {
    // Replace instead of mutating the snapshot so prior entries remain unchanged.
    let ambient = dict{}
    JsObject.copyOwnEnumerableTo(ambient, metadata)
    Dict.set(
      ambient,
      "deviceId",
      JsValue.toUnknown(
        switch metadataDeviceId(metadata) {
        | Nullable.Value(id) => id
        | _ => deviceId()
        },
      ),
    )
    Dict.set(ambient, "sessionId", JsValue.toUnknown(Identifiers.getSessionId()))
    setAmbientMetadata(logger, ambient)
    logger
  }
  {
    debug: (message, metadata) => debug(currentLogger(), message, metadata),
    info: (message, metadata) => info(currentLogger(), message, metadata),
    log: (message, metadata) => log(currentLogger(), message, metadata),
    warn: (message, metadata) => warn(currentLogger(), message, metadata),
    error: (message, metadata) => error(currentLogger(), message, metadata),
    useChild: context => React.useMemo2(() => createLogger(context, metadata), (context, metadata)),
    context: contexts,
  }
}
