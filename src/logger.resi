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

let make: option<options> => t
let create: (option<LoggerTypes.context>, option<LoggerTypes.metadata>) => t
let \"Logger": option<options> => t
let logger: t
