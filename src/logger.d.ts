import {
  type LogContext,
  type LogLevel,
  type Metadata,
  type Transport,
} from '#/logger/LoggerTypes'

export class Logger {
  static Level: typeof LogLevel
  static Context: typeof LogContext
  static create(
    context?: LogContext,
    metadata?: Record<string, unknown>,
  ): Logger
  level: LogLevel
  context: LogContext | undefined
  contextFilter: string
  ambientMetadata: Record<string, unknown>
  constructor(options?: {
    level?: LogLevel
    context?: LogContext
    contextFilter?: string
    metadata?: Record<string, unknown>
  })
  debug(message: string, metadata?: Metadata): void
  info(message: string, metadata?: Metadata): void
  log(message: string, metadata?: Metadata): void
  warn(message: string, metadata?: Metadata): void
  error(error: string | Error, metadata?: Metadata): void
  addTransport(transport: Transport): () => void
}
export const logger: Logger
