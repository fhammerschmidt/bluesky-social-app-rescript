@get external metadataDeviceId: 'metadata => Nullable.t<string> = "deviceId"

type rec t = {
  debug: 'metadata. (string, option<'metadata>) => unit,
  info: 'metadata. (string, option<'metadata>) => unit,
  log: 'metadata. (string, option<'metadata>) => unit,
  warn: 'metadata. (string, option<'metadata>) => unit,
  error: 'metadata. (LoggerTypes.message, option<'metadata>) => unit,
  useChild: LoggerTypes.context => t,
  @as("Context") context: dict<LoggerTypes.context>,
}

let deviceId = () => Identifiers.getDeviceId()->Nullable.toOption->Option.getOr("unknown")

let rec createLogger = (context, metadata): t => {
  let initial = dict{}
  JsObject.copyOwnEnumerableTo(initial, metadata)
  let logger = Logger.create(Some(context), Some(initial))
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
    logger.ambientMetadata = ambient
    logger
  }
  {
    debug: (message, metadata) => currentLogger().debug(message, metadata),
    info: (message, metadata) => currentLogger().info(message, metadata),
    log: (message, metadata) => currentLogger().log(message, metadata),
    warn: (message, metadata) => currentLogger().warn(message, metadata),
    error: (message, metadata) => currentLogger().error(message, metadata),
    useChild: context => React.useMemo2(() => createLogger(context, metadata), (context, metadata)),
    context: LoggerTypes.\"LogContext",
  }
}
