import {
  type LogContext,
  type LogLevel,
  type Metadata,
} from '#/logger/LoggerTypes'

export type ConsoleTransportEntry = {
  id: string
  timestamp: number
  level: LogLevel
  context: LogContext | undefined
  message: string | Error
  metadata: Metadata
}

export function add(entry: ConsoleTransportEntry): void
export function getEntries(): ConsoleTransportEntry[]
