import {
  type LogLevel,
  type Metadata,
  type Serializable,
} from '#/logger/LoggerTypes'
export const enabledLogLevels: {[key in LogLevel]: LogLevel[]}
export function prepareMetadata(
  metadata: Metadata,
): Record<string, Serializable>
