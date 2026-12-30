export function isObj(v: unknown): v is Record<string, unknown>
export function hasProp<K extends PropertyKey>(
  data: object,
  prop: K,
): data is Record<K, unknown>
export function isStrArray(v: unknown): v is string[]
