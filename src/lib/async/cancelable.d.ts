export {AbortError} from './AbortError'

export function cancelable<A, T>(
  f: (args: A) => Promise<T>,
  signal: AbortSignal,
): (args: A) => Promise<T>
