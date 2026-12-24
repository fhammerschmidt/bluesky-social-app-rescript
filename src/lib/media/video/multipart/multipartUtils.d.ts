export function isRetryableMultipartError(err: unknown): boolean
export function delay(ms: number, signal: AbortSignal): Promise<void>
export function retryDelayMs(attempt: number): number
